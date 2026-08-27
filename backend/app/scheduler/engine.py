from datetime import datetime, timedelta
from typing import List, Dict, Any
from app.models.task import Task, TaskPriority, TaskStatus


def get_priority_weight(priority_str: str) -> float:
    weights = {
        TaskPriority.LOW.value: 10.0,
        TaskPriority.MEDIUM.value: 25.0,
        TaskPriority.HIGH.value: 50.0,
        TaskPriority.URGENT.value: 100.0,
    }
    return weights.get(priority_str, 25.0)


def score_task(task: Task, current_time: datetime) -> float:
    # Exclude completed tasks
    if task.status == TaskStatus.COMPLETED.value or task.remaining_minutes <= 0:
        return -1.0

    priority_w = get_priority_weight(task.priority)
    
    # Deadline urgency calculation
    days_to_deadline = (task.deadline - current_time).total_seconds() / 86400.0
    
    if days_to_deadline < 0:
        # Overdue task gets highest urgency priority
        deadline_w = 200.0 + abs(days_to_deadline) * 10.0
    elif days_to_deadline <= 1.0:
        deadline_w = 120.0
    elif days_to_deadline <= 3.0:
        deadline_w = 75.0
    elif days_to_deadline <= 7.0:
        deadline_w = 40.0
    else:
        deadline_w = max(5.0, 30.0 - days_to_deadline)

    # Remaining work factor (gives appropriate priority to tasks needing attention)
    remaining_w = min(40.0, (task.remaining_minutes / 30.0) * 10.0)
    
    # Difficulty factor
    difficulty_w = task.difficulty * 4.0
    
    return priority_w + deadline_w + remaining_w + difficulty_w


class ScheduleItem:
    def __init__(self, task: Task, start_time: str, end_time: str, planned_minutes: int):
        self.task = task
        self.start_time = start_time
        self.end_time = end_time
        self.planned_minutes = planned_minutes


def generate_adaptive_schedule(
    tasks: List[Task],
    total_available_minutes: int,
    start_hour: int = 9,
    start_minute: int = 0,
    current_time: datetime = None
) -> List[Dict[str, Any]]:
    if current_time is None:
        current_time = datetime.utcnow()

    # Filter non-completed tasks with remaining minutes
    candidate_tasks = [
        t for t in tasks
        if t.status != TaskStatus.COMPLETED.value and t.remaining_minutes > 0
    ]

    # Score candidate tasks
    scored = [(t, score_task(t, current_time)) for t in candidate_tasks]
    scored.sort(key=lambda x: x[1], reverse=True)

    schedule = []
    curr_dt = datetime.now().replace(hour=start_hour, minute=start_minute, second=0, microsecond=0)
    remaining_time_budget = total_available_minutes

    session_block_duration = 45 # default 45 min focus block
    break_duration = 15        # 15 min break

    for task, score in scored:
        if remaining_time_budget < 15:
            break

        # Allocate work session for task up to task.remaining_minutes or available budget
        work_minutes = min(task.remaining_minutes, session_block_duration, remaining_time_budget)
        if work_minutes <= 0:
            continue

        start_str = curr_dt.strftime("%H:%M")
        curr_dt += timedelta(minutes=work_minutes)
        end_str = curr_dt.strftime("%H:%M")

        schedule.append({
            "task_id": task.id,
            "title": task.title,
            "priority": task.priority,
            "subject_name": task.subject.name if task.subject else "General",
            "subject_color": task.subject.color if task.subject else "#4F46E5",
            "start_time": start_str,
            "end_time": end_str,
            "planned_minutes": work_minutes,
            "remaining_minutes": max(0, task.remaining_minutes - work_minutes)
        })

        remaining_time_budget -= work_minutes

        # Add short break if time budget allows
        if remaining_time_budget >= break_duration:
            curr_dt += timedelta(minutes=break_duration)
            remaining_time_budget -= break_duration

    return schedule
