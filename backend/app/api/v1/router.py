from fastapi import APIRouter

from app.api.v1.auth import router as auth_router
from app.api.v1.subjects import router as subjects_router
from app.api.v1.tasks import router as tasks_router
from app.api.v1.dashboard import router as dashboard_router
from app.api.v1.planner import router as planner_router
from app.api.v1.focus import router as focus_router
from app.api.v1.ai import router as ai_router
from app.api.v1.analytics import router as analytics_router

api_router = APIRouter()

@api_router.get("/status", tags=["Status"])
async def get_status():
    return {
        "status": "online",
        "version": "v1"
    }

api_router.include_router(auth_router, prefix="/auth", tags=["Auth"])
api_router.include_router(subjects_router, prefix="/subjects", tags=["Subjects"])
api_router.include_router(tasks_router, prefix="/tasks", tags=["Tasks"])
api_router.include_router(dashboard_router, prefix="/dashboard", tags=["Dashboard"])
api_router.include_router(planner_router, prefix="/planner", tags=["Planner"])
api_router.include_router(focus_router, prefix="/focus", tags=["Focus"])
api_router.include_router(ai_router, prefix="/ai", tags=["AI"])
api_router.include_router(analytics_router, prefix="/analytics", tags=["Analytics"])
