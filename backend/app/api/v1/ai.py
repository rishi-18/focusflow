from typing import List
from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from pydantic import BaseModel

from app.db.session import get_db
from app.models.user import User
from app.models.task import Task
from app.ai.factory import get_ai_service
from app.ai.schemas import ParsedTaskOutput, GoalDecompositionOutput, StudyRecommendation
from app.api.deps import get_current_user

router = APIRouter()


class ParseTaskPromptRequest(BaseModel):
    prompt: str


class GoalDecompositionRequest(BaseModel):
    goal: str


@router.post("/parse-task", response_model=ParsedTaskOutput)
async def parse_task_from_prompt(
    req: ParseTaskPromptRequest,
    current_user: User = Depends(get_current_user)
):
    ai_service = get_ai_service()
    return await ai_service.parse_natural_language_task(req.prompt)


@router.post("/decompose-goal", response_model=GoalDecompositionOutput)
async def decompose_goal(
    req: GoalDecompositionRequest,
    current_user: User = Depends(get_current_user)
):
    ai_service = get_ai_service()
    return await ai_service.decompose_goal(req.goal)


@router.get("/recommendations", response_model=List[StudyRecommendation])
async def get_study_recommendations(
    db: AsyncSession = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    result = await db.execute(
        select(Task).where(Task.user_id == current_user.id)
    )
    tasks = result.scalars().all()
    ai_service = get_ai_service()
    return await ai_service.generate_study_suggestions(tasks)
