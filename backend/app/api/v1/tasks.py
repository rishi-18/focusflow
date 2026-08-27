from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, or_
from sqlalchemy.orm import selectinload

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task, TaskPriority, TaskStatus
from app.schemas.task import TaskCreate, TaskUpdate, TaskResponse
from app.api.deps import get_current_user

router = APIRouter()


@router.get("", response_model=List[TaskResponse])
async def list_tasks(
    status: Optional[TaskStatus] = Query(None),
    priority: Optional[TaskPriority] = Query(None),
    subject_id: Optional[str] = Query(None),
    search: Optional[str] = Query(None),
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    query = select(Task).options(selectinload(Task.subject)).where(Task.user_id == current_user.id)
    
    if status:
        query = query.where(Task.status == status.value)
    if priority:
        query = query.where(Task.priority == priority.value)
    if subject_id:
        query = query.where(Task.subject_id == subject_id)
    if search:
        search_pattern = f"%{search}%"
        query = query.where(
            or_(
                Task.title.ilike(search_pattern),
                Task.description.ilike(search_pattern)
            )
        )
    
    query = query.order_by(Task.deadline.asc())
    result = await db.execute(query)
    return result.scalars().all()


@router.post("", response_model=TaskResponse, status_code=status.HTTP_201_CREATED)
async def create_task(
    task_in: TaskCreate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    rem_min = task_in.remaining_minutes if task_in.remaining_minutes is not None else task_in.estimated_minutes
    task = Task(
        user_id=current_user.id,
        title=task_in.title,
        description=task_in.description,
        subject_id=task_in.subject_id,
        priority=task_in.priority.value,
        difficulty=task_in.difficulty,
        estimated_minutes=task_in.estimated_minutes,
        remaining_minutes=rem_min,
        deadline=task_in.deadline,
        status=TaskStatus.TODO.value
    )
    db.add(task)
    await db.commit()
    
    # Reload with relationships
    result = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.id == task.id)
    )
    return result.scalar_one()


@router.get("/{task_id}", response_model=TaskResponse)
async def get_task(
    task_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    result = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.id == task_id, Task.user_id == current_user.id)
    )
    task = result.scalar_one_or_none()
    if not task:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")
    return task


@router.patch("/{task_id}", response_model=TaskResponse)
async def update_task(
    task_id: str,
    task_in: TaskUpdate,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    result = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.id == task_id, Task.user_id == current_user.id)
    )
    task = result.scalar_one_or_none()
    if not task:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")

    update_data = task_in.model_dump(exclude_unset=True)
    if "priority" in update_data and update_data["priority"]:
        update_data["priority"] = update_data["priority"].value
    if "status" in update_data and update_data["status"]:
        update_data["status"] = update_data["status"].value
        if update_data["status"] == TaskStatus.COMPLETED.value:
            update_data["remaining_minutes"] = 0

    for field, value in update_data.items():
        setattr(task, field, value)

    await db.commit()
    
    result = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.id == task_id)
    )
    return result.scalar_one()


@router.delete("/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_task(
    task_id: str,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    result = await db.execute(
        select(Task).where(Task.id == task_id, Task.user_id == current_user.id)
    )
    task = result.scalar_one_or_none()
    if not task:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")
    await db.delete(task)
    await db.commit()
    return None
