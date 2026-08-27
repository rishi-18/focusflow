import uuid
from datetime import datetime
from enum import Enum
from sqlalchemy import Column, String, Text, Integer, DateTime, ForeignKey
from sqlalchemy.orm import relationship

from app.db.session import Base


class TaskPriority(str, Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"
    URGENT = "URGENT"


class TaskStatus(str, Enum):
    TODO = "TODO"
    IN_PROGRESS = "IN_PROGRESS"
    COMPLETED = "COMPLETED"
    CANCELLED = "CANCELLED"


class Task(Base):
    __tablename__ = "tasks"

    id = Column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    subject_id = Column(String(36), ForeignKey("subjects.id", ondelete="SET NULL"), nullable=True)
    title = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    priority = Column(String(20), default=TaskPriority.MEDIUM.value, nullable=False)
    difficulty = Column(Integer, default=3, nullable=False) # 1-5 scale
    estimated_minutes = Column(Integer, default=60, nullable=False)
    remaining_minutes = Column(Integer, default=60, nullable=False)
    deadline = Column(DateTime, nullable=False, index=True)
    status = Column(String(20), default=TaskStatus.TODO.value, nullable=False, index=True)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)

    # Relationships
    user = relationship("User", back_populates="tasks")
    subject = relationship("Subject", back_populates="tasks")
    focus_sessions = relationship("FocusSession", back_populates="task", cascade="all, delete-orphan")
    plan_items = relationship("PlanItem", back_populates="task", cascade="all, delete-orphan")
