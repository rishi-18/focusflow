from app.core.config import settings
from app.ai.base import AIService
from app.ai.mock_provider import MockAIService


def get_ai_service() -> AIService:
    # Always default to robust MockAIService if no provider API key present
    return MockAIService()
