from datetime import datetime
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from pydantic import BaseModel

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task, TaskStatus
from app.models.focus_session import FocusSession
from app.api.deps import get_current_user

router = APIRouter()


class FocusSessionCreate(BaseModel):
    task_id: Optional[str] = None
    planned_duration_minutes: int
    actual_duration_minutes: int
    completed: bool = True


class FocusSessionResponse(BaseModel):
    id: str
    user_id: str
    task_id: Optional[str] = None
    planned_duration_minutes: int
    actual_duration_minutes: int
    start_time: datetime
    completed: bool


@router.post("/sessions", response_model=FocusSessionResponse, status_code=status.HTTP_201_CREATED)
async def record_focus_session(
    session_in: FocusSessionCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    focus_session = FocusSession(
        user_id=current_user.id,
        task_id=session_in.task_id,
        planned_duration_minutes=session_in.planned_duration_minutes,
        actual_duration_minutes=session_in.actual_duration_minutes,
        start_time=datetime.utcnow(),
        end_time=datetime.utcnow(),
        completed=session_in.completed
    )
    db.add(focus_session)
    await db.commit()

    # Deduct actual_duration_minutes from remaining task time if associated
    if session_in.task_id:
        task_res = await db.execute(
            select(Task).where(Task.id == session_in.task_id, Task.user_id == current_user.id)
        )
        task = task_res.scalar_one_or_none()
        if task:
            task.remaining_minutes = max(0, task.remaining_minutes - session_in.actual_duration_minutes)
            if task.remaining_minutes == 0:
                task.status = TaskStatus.COMPLETED.value
            elif task.status == TaskStatus.TODO.value:
                task.status = TaskStatus.IN_PROGRESS.value
            await db.commit()

    await db.refresh(focus_session)
    return focus_session


@router.get("/sessions", response_model=List[FocusSessionResponse])
async def list_focus_sessions(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    result = await db.execute(
        select(FocusSession)
        .where(FocusSession.user_id == current_user.id)
        .order_by(FocusSession.start_time.desc())
    )
    return result.scalars().all()
