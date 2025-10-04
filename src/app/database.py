"""
데이터베이스 모의 레이어
실제 운영 환경에서는 SQLAlchemy, MongoDB 등을 사용할 수 있습니다.
"""

from typing import List, Optional
from datetime import datetime
from app.models import User, UserCreate

class UserDatabase:
    def __init__(self):
        self.users = []
        self.next_id = 1
    
    def create_user(self, user_data: UserCreate) -> User:
        """새 사용자 생성"""
        user_dict = {
            "id": self.next_id,
            "name": user_data.name,
            "email": user_data.email,
            "created_at": datetime.now()
        }
        
        self.users.append(user_dict)
        self.next_id += 1
        
        return User(**user_dict)
    
    def get_user(self, user_id: int) -> Optional[User]:
        """특정 사용자 조회"""
        for user in self.users:
            if user["id"] == user_id:
                return User(**user)
        return None
    
    def get_all_users(self) -> List[User]:
        """모든 사용자 조회"""
        return [User(**user) for user in self.users]
    
    def delete_user(self, user_id: int) -> Optional[User]:
        """사용자 삭제"""
        for i, user in enumerate(self.users):
            if user["id"] == user_id:
                deleted_user = self.users.pop(i)
                return User(**deleted_user)
        return None
    
    def get_user_count(self) -> int:
        """사용자 수 반환"""
        return len(self.users)

# 전역 데이터베이스 인스턴스
db = UserDatabase()