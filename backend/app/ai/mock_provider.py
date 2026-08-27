from typing import List
from app.ai.base import AIService
from app.ai.schemas import ParsedTaskOutput, GoalDecompositionOutput, SubtaskOutput, StudyRecommendation
from app.models.task import Task, TaskPriority


class MockAIService(AIService):
    async def parse_natural_language_task(self, prompt: str) -> ParsedTaskOutput:
        clean_prompt = prompt.strip()
        priority = TaskPriority.MEDIUM
        if "urgent" in clean_prompt.lower() or "asap" in clean_prompt.lower():
            priority = TaskPriority.URGENT
        elif "important" in clean_prompt.lower() or "high" in clean_prompt.lower():
            priority = TaskPriority.HIGH

        days = 3
        if "tomorrow" in clean_prompt.lower():
            days = 1
        elif "friday" in clean_prompt.lower():
            days = 4
        elif "monday" in clean_prompt.lower():
            days = 5

        return ParsedTaskOutput(
            title=clean_prompt.capitalize(),
            description=f"Structured task extracted from input: '{prompt}'",
            priority=priority,
            difficulty=3,
            estimated_minutes=90,
            deadline_days_from_now=days
        )

    async def decompose_goal(self, goal: str) -> GoalDecompositionOutput:
        return GoalDecompositionOutput(
            goal=goal,
            subtasks=[
                SubtaskOutput(title=f"Review foundational concepts for {goal}", estimated_minutes=45, priority=TaskPriority.HIGH),
                SubtaskOutput(title=f"Solve practice problems & past papers for {goal}", estimated_minutes=60, priority=TaskPriority.HIGH),
                SubtaskOutput(title=f"Create summary sheet & final revision for {goal}", estimated_minutes=30, priority=TaskPriority.MEDIUM)
            ]
        )

    async def generate_study_suggestions(self, tasks: List[Task]) -> List[StudyRecommendation]:
        if not tasks:
            return [
                StudyRecommendation(
                    title="Schedule your first study session",
                    advice="You have no active tasks. Add your subjects and upcoming deadlines to let FocusFlow build your schedule.",
                    suggested_action="Create Task"
                )
            ]

        high_priority = [t for t in tasks if t.priority in (TaskPriority.HIGH.value, TaskPriority.URGENT.value)]
        recs = []
        if high_priority:
            t = high_priority[0]
            recs.append(
                StudyRecommendation(
                    title=f"Prioritize {t.title}",
                    advice=f"This task is marked as {t.priority} priority with a tight deadline. Allocate a 45-minute focus session today.",
                    suggested_action="Start Focus Session"
                )
            )

        recs.append(
            StudyRecommendation(
                title="Use 45/15 Pomodoro Cycles",
                advice="Research shows university students maintain peak cognitive retention with 45 minutes of focus followed by 15-minute breaks.",
                suggested_action="Open Focus Mode"
            )
        )
        return recs
