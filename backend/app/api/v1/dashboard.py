from datetime import datetime, date, timedelta
from typing import List, Optional
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from sqlalchemy.orm import selectinload
from pydantic import BaseModel

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task, TaskStatus
from app.models.focus_session import FocusSession
from app.schemas.task import TaskResponse
from app.api.deps import get_current_user
from app.scheduler.engine import score_task

router = APIRouter()


class DashboardStatsResponse(BaseModel):
    user_name: str
    today_progress_percent: int
    completed_tasks_count: int
    remaining_tasks_count: int
    today_focus_minutes: int
    current_streak_days: int
    upcoming_tasks: List[TaskResponse]
    next_task: Optional[TaskResponse] = None


@router.get("", response_model=DashboardStatsResponse)
async def get_dashboard_stats(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # All tasks for user
    tasks_res = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.user_id == current_user.id)
    )
    all_tasks = tasks_res.scalars().all()
    
    completed_count = sum(1 for t in all_tasks if t.status == TaskStatus.COMPLETED.value)
    total_count = len(all_tasks)
    progress_percent = int((completed_count / total_count * 100)) if total_count > 0 else 0
    remaining_count = total_count - completed_count
    
    # Today's Focus Minutes
    today_start = datetime.utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
    focus_res = await db.execute(
        select(func.sum(FocusSession.actual_duration_minutes))
        .where(
            FocusSession.user_id == current_user.id,
            FocusSession.start_time >= today_start,
            FocusSession.completed == True
        )
    )
    today_focus_minutes = focus_res.scalar() or 0

    # Streak calculation (consecutive days with completed focus sessions or tasks)
    streak_days = 1 if (today_focus_minutes > 0 or completed_count > 0) else 0

    # Active upcoming tasks
    active_tasks = [t for t in all_tasks if t.status in (TaskStatus.TODO.value, TaskStatus.IN_PROGRESS.value)]
    active_tasks.sort(key=lambda t: t.deadline)
    upcoming_tasks = active_tasks[:5]

    # Highest recommended next task using scheduling score
    next_task = None
    if active_tasks:
        now = datetime.utcnow()
        scored_tasks = [(t, score_task(t, now)) for t in active_tasks]
        scored_tasks.sort(key=lambda x: x[1], reverse=True)
        next_task = scored_tasks[0][0]

    return DashboardStatsResponse(
        user_name=current_user.full_name,
        today_progress_percent=progress_percent,
        completed_tasks_count=completed_count,
        remaining_tasks_count=remaining_count,
        today_focus_minutes=today_focus_minutes,
        current_streak_days=streak_days,
        upcoming_tasks=upcoming_tasks,
        next_task=next_task
    )
