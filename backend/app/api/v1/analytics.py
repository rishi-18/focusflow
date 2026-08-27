from datetime import datetime, timedelta
from typing import List, Dict
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from sqlalchemy.orm import selectinload
from pydantic import BaseModel

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task, TaskStatus
from app.models.focus_session import FocusSession
from app.api.deps import get_current_user

router = APIRouter()


class SubjectBreakdown(BaseModel):
    subject_name: str
    color: str
    minutes: int


class WeeklyMetric(BaseModel):
    day: str # Mon, Tue, etc.
    focus_minutes: int


class AnalyticsOverviewResponse(BaseModel):
    total_focus_minutes: int
    completed_tasks_count: int
    completion_rate_percent: int
    planned_vs_actual_ratio: float
    subject_breakdown: List[SubjectBreakdown]
    weekly_focus: List[WeeklyMetric]


@router.get("", response_model=AnalyticsOverviewResponse)
async def get_analytics(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Total Focus Sessions
    sessions_res = await db.execute(
        select(FocusSession)
        .options(selectinload(FocusSession.task).selectinload(Task.subject))
        .where(FocusSession.user_id == current_user.id, FocusSession.completed == True)
    )
    sessions = sessions_res.scalars().all()
    
    total_focus_min = sum(s.actual_duration_minutes for s in sessions)
    total_planned_min = sum(s.planned_duration_minutes for s in sessions)
    planned_vs_actual = round(total_focus_min / total_planned_min, 2) if total_planned_min > 0 else 1.0

    # Tasks stats
    tasks_res = await db.execute(
        select(Task).where(Task.user_id == current_user.id)
    )
    tasks = tasks_res.scalars().all()
    total_tasks = len(tasks)
    completed_tasks = sum(1 for t in tasks if t.status == TaskStatus.COMPLETED.value)
    completion_rate = int((completed_tasks / total_tasks * 100)) if total_tasks > 0 else 0

    # Subject breakdown
    subject_minutes: Dict[str, Dict[str, Any]] = {}
    for s in sessions:
        if s.task and s.task.subject:
            sub_name = s.task.subject.name
            color = s.task.subject.color
        else:
            sub_name = "General"
            color = "#4F46E5"

        if sub_name not in subject_minutes:
            subject_minutes[sub_name] = {"name": sub_name, "color": color, "minutes": 0}
        subject_minutes[sub_name]["minutes"] += s.actual_duration_minutes

    subject_list = [
        SubjectBreakdown(subject_name=v["name"], color=v["color"], minutes=v["minutes"])
        for v in subject_minutes.values()
    ]

    # Weekly focus timeline (Last 7 days)
    days_map = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    weekly = []
    now = datetime.utcnow()
    for i in range(6, -1, -1):
        day_date = now - timedelta(days=i)
        day_str = days_map[day_date.weekday()]
        start_day = day_date.replace(hour=0, minute=0, second=0, microsecond=0)
        end_day = day_date.replace(hour=23, minute=59, second=59, microsecond=999999)

        day_min = sum(
            s.actual_duration_minutes for s in sessions
            if start_day <= s.start_time <= end_day
        )
        weekly.append(WeeklyMetric(day=day_str, focus_minutes=day_min))

    return AnalyticsOverviewResponse(
        total_focus_minutes=total_focus_min,
        completed_tasks_count=completed_tasks,
        completion_rate_percent=completion_rate,
        planned_vs_actual_ratio=planned_vs_actual,
        subject_breakdown=subject_list,
        weekly_focus=weekly
    )
