from fastapi import FastAPI, HTTPException
from typing import List
import datetime
import time

from app.models import User, UserCreate
from app.database import db

# 애플리케이션 시작 시간 (업타임 계산용)
start_time = time.time()

app = FastAPI(
    title="FastAPI 예제 API",
    description="uv와 Docker를 사용한 FastAPI 샘플 애플리케이션",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)


@app.get("/")
async def root():
    """루트 엔드포인트 - API 기본 정보"""
    return {"message": "FastAPI + uv + Docker 예제에 오신 것을 환영합니다!", "docs": "/docs", "redoc": "/redoc"}


@app.get("/health")
async def health_check():
    """헬스 체크 엔드포인트"""
    current_time = time.time()
    uptime_seconds = current_time - start_time
    uptime_str = f"{uptime_seconds:.2f}초"

    return {"status": "healthy", "timestamp": datetime.datetime.now().isoformat(), "uptime": uptime_str}


@app.get("/users", response_model=List[User])
async def get_users():
    """모든 사용자 목록 조회"""
    return db.get_all_users()


@app.get("/users/{user_id}", response_model=User)
async def get_user(user_id: int):
    """특정 사용자 조회"""
    user = db.get_user(user_id)
    if user is None:
        raise HTTPException(status_code=404, detail="사용자를 찾을 수 없습니다")
    return user


@app.post("/users", response_model=User)
async def create_user(user: UserCreate):
    """새 사용자 생성"""
    return db.create_user(user)


@app.delete("/users/{user_id}")
async def delete_user(user_id: int):
    """사용자 삭제"""
    deleted_user = db.delete_user(user_id)
    if deleted_user is None:
        raise HTTPException(status_code=404, detail="사용자를 찾을 수 없습니다")

    return {"message": f"사용자 '{deleted_user.name}'이(가) 삭제되었습니다"}


@app.get("/info")
async def get_info():
    """애플리케이션 정보"""
    return {
        "app_name": "FastAPI Example",
        "version": "1.0.0",
        "python_version": "3.11",
        "total_users": db.get_user_count(),
        "endpoints": ["/", "/health", "/users", "/users/{user_id}", "/info"],
    }


@app.get("/metrics")
async def get_metrics():
    """기본 메트릭 정보 제공"""
    return {"total_users": db.get_user_count(), "uptime_seconds": time.time() - start_time}
