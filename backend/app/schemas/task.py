from datetime import datetime
from typing import Optional
from pydantic import BaseModel, Field, ConfigDict
from app.models.task import TaskPriority, TaskStatus
from app.schemas.subject import SubjectResponse


class TaskCreate(BaseModel):
    title: str
    description: Optional[str] = None
    subject_id: Optional[str] = None
    priority: TaskPriority = TaskPriority.MEDIUM
    difficulty: int = Field(default=3, ge=1, le=5)
    estimated_minutes: int = Field(default=60, gt=0)
    remaining_minutes: Optional[int] = None
    deadline: datetime


class TaskUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    subject_id: Optional[str] = None
    priority: Optional[TaskPriority] = None
    difficulty: Optional[int] = Field(default=None, ge=1, le=5)
    estimated_minutes: Optional[int] = Field(default=None, gt=0)
    remaining_minutes: Optional[int] = Field(default=None, ge=0)
    deadline: Optional[datetime] = None
    status: Optional[TaskStatus] = None


class TaskResponse(BaseModel):
    id: str
    user_id: str
    subject_id: Optional[str] = None
    title: str
    description: Optional[str] = None
    priority: TaskPriority
    difficulty: int
    estimated_minutes: int
    remaining_minutes: int
    deadline: datetime
    status: TaskStatus
    created_at: datetime
    updated_at: datetime
    subject: Optional[SubjectResponse] = None

    model_config = ConfigDict(from_attributes=True)
