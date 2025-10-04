# FastAPI + uv + Docker 예제

uv와 Docker를 사용한 FastAPI 애플리케이션 예제입니다.

## 기능

- ✅ FastAPI 웹 프레임워크
- ✅ uv를 사용한 빠른 패키지 관리
- ✅ 멀티스테이지 Docker 빌드
- ✅ Distroless 이미지로 보안 강화
- ✅ RESTful API (사용자 CRUD)
- ✅ Pydantic 데이터 검증
- ✅ 자동 API 문서 생성
- ✅ 헬스 체크 엔드포인트

## API 엔드포인트

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | 루트 엔드포인트 |
| GET | `/health` | 헬스 체크 |
| GET | `/users` | 모든 사용자 조회 |
| GET | `/users/{id}` | 특정 사용자 조회 |
| POST | `/users` | 새 사용자 생성 |
| DELETE | `/users/{id}` | 사용자 삭제 |
| GET | `/info` | 애플리케이션 정보 |
| GET | `/docs` | Swagger UI |
| GET | `/redoc` | ReDoc |

## 로컬 개발

### 1. 의존성 설치
```bash
uv sync
```

### 2. 개발 서버 실행
```bash
uv run uvicorn app.main:app --reload
```

서버가 실행되면 http://localhost:8000 에서 접근할 수 있습니다.

## Docker 사용

### 1. 이미지 빌드
```bash
docker build -t fastapi-app .
```

### 2. 컨테이너 실행
```bash
docker run -p 8000:8000 fastapi-app
```

### 3. Docker Compose 사용
```bash
# 백그라운드 실행
docker compose up -d

# 로그 확인
docker compose logs -f

# 중지
docker compose down
```

## 사용 예제

### 사용자 생성
```bash
curl -X POST "http://localhost:8000/users" \
     -H "Content-Type: application/json" \
     -d '{"name": "홍길동", "email": "hong@example.com"}'
```

### 사용자 목록 조회
```bash
curl "http://localhost:8000/users"
```

### 헬스 체크
```bash
curl "http://localhost:8000/health"
```

## 프로젝트 구조

```
.
├── app/
│   ├── __init__.py
│   ├── main.py          # FastAPI 애플리케이션
│   ├── models.py        # Pydantic 모델
│   └── database.py      # 데이터베이스 레이어
├── Dockerfile           # Docker 이미지 빌드
├── docker-compose.yml   # Docker Compose 설정
├── .dockerignore        # Docker 빌드 제외 파일
├── pyproject.toml       # 프로젝트 설정 및 의존성
├── uv.lock             # 의존성 잠금 파일
└── README.md           # 이 파일
```

## 기술 스택

- **FastAPI**: 현대적이고 빠른 웹 프레임워크
- **uv**: 빠른 Python 패키지 관리자
- **Docker**: 컨테이너화
- **Distroless**: 최소한의 보안 이미지
- **Pydantic**: 데이터 검증 및 직렬화
