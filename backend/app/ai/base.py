from abc import ABC, abstractmethod
from typing import List
from app.ai.schemas import ParsedTaskOutput, GoalDecompositionOutput, StudyRecommendation
from app.models.task import Task


class AIService(ABC):
    @abstractmethod
    async def parse_natural_language_task(self, prompt: str) -> ParsedTaskOutput:
        pass

    @abstractmethod
    async def decompose_goal(self, goal: str) -> GoalDecompositionOutput:
        pass

    @abstractmethod
    async def generate_study_suggestions(self, tasks: List[Task]) -> List[StudyRecommendation]:
        pass
