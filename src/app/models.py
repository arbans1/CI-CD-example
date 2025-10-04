from pydantic import BaseModel, EmailStr
from typing import Optional, List
from datetime import datetime

class UserBase(BaseModel):
    name: str
    email: str

class UserCreate(UserBase):
    pass

class User(UserBase):
    id: int
    created_at: datetime
    
    class Config:
        from_attributes = True

class HealthResponse(BaseModel):
    status: str
    timestamp: str
    uptime: Optional[str] = None

class AppInfo(BaseModel):
    app_name: str
    version: str
    python_version: str
    total_users: int
    endpoints: List[str]

class ErrorResponse(BaseModel):
    error: str
    detail: Optional[str] = None