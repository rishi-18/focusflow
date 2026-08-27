import uuid
from datetime import datetime
from enum import Enum
from sqlalchemy import Column, String, Integer, DateTime, ForeignKey
from sqlalchemy.orm import relationship

from app.db.session import Base


class PlanItemStatus(str, Enum):
    PENDING = "PENDING"
    IN_PROGRESS = "IN_PROGRESS"
    COMPLETED = "COMPLETED"
    SKIPPED = "SKIPPED"


class DailyPlan(Base):
    __tablename__ = "daily_plans"

    id = Column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    user_id = Column(String(36), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    plan_date = Column(String(10), nullable=False, index=True) # YYYY-MM-DD
    total_available_minutes = Column(Integer, nullable=False)
    generated_at = Column(DateTime, default=datetime.utcnow, nullable=False)

    # Relationships
    user = relationship("User", back_populates="daily_plans")
    items = relationship("PlanItem", back_populates="daily_plan", cascade="all, delete-orphan")


class PlanItem(Base):
    __tablename__ = "plan_items"

    id = Column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    daily_plan_id = Column(String(36), ForeignKey("daily_plans.id", ondelete="CASCADE"), nullable=False, index=True)
    task_id = Column(String(36), ForeignKey("tasks.id", ondelete="CASCADE"), nullable=False)
    start_time = Column(String(5), nullable=False) # HH:MM
    end_time = Column(String(5), nullable=False)   # HH:MM
    planned_minutes = Column(Integer, nullable=False)
    completed_minutes = Column(Integer, default=0, nullable=False)
    status = Column(String(20), default=PlanItemStatus.PENDING.value, nullable=False)

    # Relationships
    daily_plan = relationship("DailyPlan", back_populates="items")
    task = relationship("Task", back_populates="plan_items")
