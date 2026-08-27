from datetime import datetime
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from sqlalchemy.orm import selectinload
from pydantic import BaseModel

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task, TaskStatus
from app.models.daily_plan import DailyPlan, PlanItem, PlanItemStatus
from app.scheduler.engine import generate_adaptive_schedule
from app.api.deps import get_current_user

router = APIRouter()


class GeneratePlanRequest(BaseModel):
    total_available_minutes: int = 180 # default 3 hours
    start_hour: int = 9
    start_minute: int = 0


class PlanItemResponse(BaseModel):
    id: str
    task_id: str
    title: str
    subject_name: str
    subject_color: str
    start_time: str
    end_time: str
    planned_minutes: int
    completed_minutes: int
    status: PlanItemStatus


class DailyPlanResponse(BaseModel):
    id: str
    plan_date: str
    total_available_minutes: int
    items: List[PlanItemResponse]


@router.post("/generate", response_model=DailyPlanResponse)
async def generate_plan(
    req: GeneratePlanRequest,
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    today_str = datetime.utcnow().strftime("%Y-%m-%d")

    # Fetch user active tasks
    tasks_res = await db.execute(
        select(Task).options(selectinload(Task.subject)).where(Task.user_id == current_user.id)
    )
    tasks = tasks_res.scalars().all()

    # Generate schedule items via engine
    scheduled_items = generate_adaptive_schedule(
        tasks=tasks,
        total_available_minutes=req.total_available_minutes,
        start_hour=req.start_hour,
        start_minute=req.start_minute
    )

    # Delete existing plan for today if present
    existing_res = await db.execute(
        select(DailyPlan).where(DailyPlan.user_id == current_user.id, DailyPlan.plan_date == today_str)
    )
    existing_plan = existing_res.scalar_one_or_none()
    if existing_plan:
        await db.delete(existing_plan)
        await db.commit()

    # Create new DailyPlan
    daily_plan = DailyPlan(
        user_id=current_user.id,
        plan_date=today_str,
        total_available_minutes=req.total_available_minutes
    )
    db.add(daily_plan)
    await db.commit()
    await db.refresh(daily_plan)

    items_response = []
    for item_data in scheduled_items:
        plan_item = PlanItem(
            daily_plan_id=daily_plan.id,
            task_id=item_data["task_id"],
            start_time=item_data["start_time"],
            end_time=item_data["end_time"],
            planned_minutes=item_data["planned_minutes"],
            completed_minutes=0,
            status=PlanItemStatus.PENDING.value
        )
        db.add(plan_item)
        await db.commit()
        await db.refresh(plan_item)

        items_response.append(
            PlanItemResponse(
                id=plan_item.id,
                task_id=item_data["task_id"],
                title=item_data["title"],
                subject_name=item_data["subject_name"],
                subject_color=item_data["subject_color"],
                start_time=item_data["start_time"],
                end_time=item_data["end_time"],
                planned_minutes=item_data["planned_minutes"],
                completed_minutes=0,
                status=PlanItemStatus.PENDING
            )
        )

    return DailyPlanResponse(
        id=daily_plan.id,
        plan_date=today_str,
        total_available_minutes=req.total_available_minutes,
        items=items_response
    )


@router.get("/today", response_model=Optional[DailyPlanResponse])
async def get_today_plan(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    today_str = datetime.utcnow().strftime("%Y-%m-%d")
    result = await db.execute(
        select(DailyPlan)
        .options(selectinload(DailyPlan.items).selectinload(PlanItem.task).selectinload(Task.subject))
        .where(DailyPlan.user_id == current_user.id, DailyPlan.plan_date == today_str)
    )
    daily_plan = result.scalar_one_or_none()
    if not daily_plan:
        return None

    items_res = []
    for item in daily_plan.items:
        task = item.task
        subject_name = task.subject.name if task and task.subject else "General"
        subject_color = task.subject.color if task and task.subject else "#4F46E5"
        items_res.append(
            PlanItemResponse(
                id=item.id,
                task_id=item.task_id,
                title=task.title if task else "Task",
                subject_name=subject_name,
                subject_color=subject_color,
                start_time=item.start_time,
                end_time=item.end_time,
                planned_minutes=item.planned_minutes,
                completed_minutes=item.completed_minutes,
                status=PlanItemStatus(item.status)
            )
        )

    return DailyPlanResponse(
        id=daily_plan.id,
        plan_date=daily_plan.plan_date,
        total_available_minutes=daily_plan.total_available_minutes,
        items=items_res
    )
