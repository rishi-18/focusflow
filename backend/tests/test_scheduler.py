from datetime import datetime, timedelta
import pytest
from app.models.task import Task, TaskPriority, TaskStatus
from app.scheduler.engine import score_task, generate_adaptive_schedule


def test_scheduling_score_urgency_and_priority():
    now = datetime.utcnow()
    
    # Task A: High priority, deadline in 5 days
    task_a = Task(
        id="1",
        title="DSA Graphs",
        priority=TaskPriority.HIGH.value,
        difficulty=4,
        remaining_minutes=120,
        deadline=now + timedelta(days=5),
        status=TaskStatus.TODO.value
    )

    # Task B: Overdue task
    task_b = Task(
        id="2",
        title="DBMS Assignment",
        priority=TaskPriority.MEDIUM.value,
        difficulty=3,
        remaining_minutes=60,
        deadline=now - timedelta(days=1),
        status=TaskStatus.TODO.value
    )

    # Task C: Completed task
    task_c = Task(
        id="3",
        title="Flutter Auth",
        priority=TaskPriority.HIGH.value,
        difficulty=2,
        remaining_minutes=0,
        deadline=now + timedelta(days=2),
        status=TaskStatus.COMPLETED.value
    )

    score_a = score_task(task_a, now)
    score_b = score_task(task_b, now)
    score_c = score_task(task_c, now)

    # Overdue task should score significantly higher than future deadline task
    assert score_b > score_a
    # Completed task should score -1 (excluded)
    assert score_c == -1.0


def test_generate_adaptive_schedule_time_budget():
    now = datetime.utcnow()
    t1 = Task(
        id="t1",
        title="Task 1",
        priority=TaskPriority.URGENT.value,
        difficulty=5,
        remaining_minutes=60,
        deadline=now + timedelta(days=1),
        status=TaskStatus.TODO.value
    )
    t2 = Task(
        id="t2",
        title="Task 2",
        priority=TaskPriority.MEDIUM.value,
        difficulty=2,
        remaining_minutes=60,
        deadline=now + timedelta(days=4),
        status=TaskStatus.TODO.value
    )

    schedule = generate_adaptive_schedule([t1, t2], total_available_minutes=120)
    assert len(schedule) >= 1
    assert schedule[0]["task_id"] == "t1"
    assert schedule[0]["planned_minutes"] == 45
