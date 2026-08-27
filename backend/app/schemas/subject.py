from datetime import datetime
from pydantic import BaseModel, ConfigDict


class SubjectCreate(BaseModel):
    name: str
    color: str = "#4F46E5"


class SubjectResponse(BaseModel):
    id: str
    user_id: str
    name: str
    color: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
