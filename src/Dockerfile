# -------------------- Stage 1: Builder --------------------
# 이 스테이지는 소스 코드를 빌드하고 프로덕션 의존성을 포함한
# 이식 가능한 가상환경(.venv)을 생성합니다.

# ARM 아키텍처(예: Apple Silicon)와의 호환성을 위해 빌드 플랫폼을 명시합니다.
FROM ghcr.io/astral-sh/uv:python3.11-bookworm-slim AS builder

WORKDIR /app

# Docker 레이어 캐시를 활용하기 위해 의존성 관련 파일을 먼저 복사합니다.
COPY pyproject.toml uv.lock* ./

# uv sync로 가상환경을 생성하고 프로덕션 의존성을 설치합니다.
RUN uv sync --frozen --no-dev --no-cache

# 애플리케이션 소스 코드를 복사합니다.
COPY . .


# -------------------- Stage 2: Final Image --------------------
# 이 스테이지는 빌드된 애플리케이션을 실행하기 위한
# 최소한의 경량 이미지를 생성합니다.

# 보안을 강화하고 이미지 크기를 최소화하기 위해 distroless 이미지를 사용합니다.
FROM gcr.io/distroless/python3-debian12

# nonroot 사용자로 실행하여 보안을 강화합니다.
USER nonroot
WORKDIR /app

# Builder 스테이지에서 생성된 소스 코드와 가상환경을 복사합니다.
COPY --from=builder --chown=nonroot:nonroot /app /app

# distroless 환경에서 Python이 가상환경의 실행 파일과 패키지를 찾도록 경로를 설정합니다.
ENV PATH="/app/.venv/bin:$PATH"
ENV PYTHONPATH="/app/.venv/lib/python3.11/site-packages"

# Python 로그 버퍼링을 비활성화하고, .pyc 파일 생성을 방지합니다.
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# 컨테이너가 8000번 포트를 외부에 노출하도록 설정합니다.
EXPOSE 8000

# uvicorn을 모듈 형태로 실행하여 애플리케이션을 시작합니다.
CMD ["-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
