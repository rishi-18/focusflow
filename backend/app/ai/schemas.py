from datetime import datetime, timedelta
from typing import List, Optional
from pydantic import BaseModel, Field
from app.models.task import TaskPriority


class ParsedTaskOutput(BaseModel):
    title: str
    description: Optional[str] = None
    priority: TaskPriority = TaskPriority.MEDIUM
    difficulty: int = Field(default=3, ge=1, le=5)
    estimated_minutes: int = Field(default=60, gt=0)
    deadline_days_from_now: int = Field(default=3, ge=1)


class SubtaskOutput(BaseModel):
    title: str
    estimated_minutes: int = 45
    priority: TaskPriority = TaskPriority.MEDIUM


class GoalDecompositionOutput(BaseModel):
    goal: str
    subtasks: List[SubtaskOutput]


class StudyRecommendation(BaseModel):
    title: str
    advice: str
    suggested_action: str
