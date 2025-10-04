# ==============================================================================
# 0. Terraform 및 Google Cloud Provider 설정
#
# Terraform 실행에 필요한 Provider 버전과 Google Cloud 인증 정보 정의
# ==============================================================================
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

# Cloud Build 서비스 계정 ID 구성을 위한 현재 프로젝트 정보 조회
data "google_project" "project" {}

# ==============================================================================
# 1. 입력 변수 정의 (Variables)
#
# Terraform 구성 실행에 필요한 변수 정의
# terraform.tfvars 파일 또는 커맨드 라인 옵션을 통해 값 전달
# ==============================================================================
variable "gcp_project_id" {
  type        = string
  description = "인프라를 배포할 대상 Google Cloud 프로젝트 ID"
}
variable "gcp_region" {
  type        = string
  description = "모든 리소스를 생성할 Google Cloud 리전 (예: 'asia-northeast3')"
}
variable "gcp_service_name" {
  type        = string
  description = "Cloud Run 서비스, Artifact Registry 저장소 등 리소스에 공통으로 사용할 이름"
}
variable "github_owner" {
  type        = string
  description = "Cloud Build 트리거와 연결할 GitHub 저장소의 소유자 (계정 또는 조직)"
}
variable "github_repo_name" {
  type        = string
  description = "Cloud Build 트리거와 연결할 GitHub 저장소의 이름"
}

# ==============================================================================
# 2. Google Cloud 서비스 API 활성화
#
# 리소스 생성을 위한 Google Cloud 서비스 API 활성화
# ==============================================================================
resource "google_project_service" "apis" {
  for_each = toset([
    "run.googleapis.com",              # Cloud Run API
    "cloudbuild.googleapis.com",       # Cloud Build API
    "artifactregistry.googleapis.com", # Artifact Registry API
    "iam.googleapis.com",              # IAM API
  ])
  service                    = each.key
  disable_on_destroy         = false
  disable_dependent_services = true
}

# ==============================================================================
# 3. Artifact Registry 저장소 생성
#
# Cloud Build를 통해 빌드된 Docker 컨테이너 이미지 저장소
# ==============================================================================
resource "google_artifact_registry_repository" "docker_repo" {
  depends_on    = [google_project_service.apis]
  location      = var.gcp_region
  repository_id = "${var.gcp_service_name}-repo"
  description   = "Repository for container images built by Cloud Build."
  format        = "DOCKER"
}

# ==============================================================================
# 4. Cloud Run 서비스 배포
#
# CI/CD 파이프라인의 최종 배포 대상인 Cloud Run 서비스 정의
# ==============================================================================
resource "google_cloud_run_v2_service" "main_service" {
  name       = var.gcp_service_name
  location   = var.gcp_region
  depends_on = [google_project_service.apis]

  template {
    containers {
      # 최초 배포 시 사용할 기본 이미지. CI/CD 실행 시 덮어쓰임
      image = "us-docker.pkg.dev/cloudrun/container/hello"

      ports {
        container_port = 8000
      }
    }
  }
}

# ==============================================================================
# 5. Cloud Run 서비스 접근 권한 설정
#
# 생성된 Cloud Run 서비스에 대한 외부 접근 허용 (`allUsers`에게 `run.invoker` 역할 부여)
# ==============================================================================
resource "google_cloud_run_service_iam_member" "public_access" {
  location = google_cloud_run_v2_service.main_service.location
  project  = google_cloud_run_v2_service.main_service.project
  service  = google_cloud_run_v2_service.main_service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# ==============================================================================
# 6. Cloud Build 트리거 생성 (CI/CD 파이프라인의 핵심)
#
# GitHub PUSH 이벤트 발생 시, 빌드부터 배포까지 실행하는 CI/CD 파이프라인의 핵심 트리거
# ==============================================================================
resource "google_cloudbuild_trigger" "main_branch_trigger" {
  name     = "${var.gcp_service_name}-main-branch-trigger"
  location = var.gcp_region # 트리거 리소스를 특정 리전에 명시적으로 생성

  # 1세대(Gen 1) 방식으로 GitHub 저장소를 직접 연결
  # 사전 조건: GCP 콘솔에서 GitHub 계정 연동이 완료되어 있어야 함
  github {
    owner = var.github_owner
    name  = var.github_repo_name
    push {
      branch = "^main$" # 'main' 브랜치 PUSH 이벤트에만 반응
    }
  }

  # 트리거 실행 시 수행할 빌드 단계 정의
  build {
    # Step 1: 소스 코드를 Docker 이미지로 빌드
    step {
      name = "gcr.io/cloud-builders/docker"
      args = ["build", "-t", "${google_artifact_registry_repository.docker_repo.location}-docker.pkg.dev/${var.gcp_project_id}/${google_artifact_registry_repository.docker_repo.repository_id}/${var.gcp_service_name}:$SHORT_SHA", "./src"]
    }
    # Step 2: 빌드된 이미지를 Artifact Registry로 푸시
    step {
      name = "gcr.io/cloud-builders/docker"
      args = ["push", "${google_artifact_registry_repository.docker_repo.location}-docker.pkg.dev/${var.gcp_project_id}/${google_artifact_registry_repository.docker_repo.repository_id}/${var.gcp_service_name}:$SHORT_SHA"]
    }
    # Step 3: 새로운 이미지로 Cloud Run 서비스 업데이트(배포)
    step {
      name       = "gcr.io/cloud-builders/gcloud"
      entrypoint = "gcloud"
      args       = ["run", "deploy", google_cloud_run_v2_service.main_service.name, "--image", "${google_artifact_registry_repository.docker_repo.location}-docker.pkg.dev/${var.gcp_project_id}/${google_artifact_registry_repository.docker_repo.repository_id}/${var.gcp_service_name}:$SHORT_SHA", "--region", var.gcp_region]
    }
    # 빌드 결과물로 생성된 최종 이미지 정보 명시
    images = ["${google_artifact_registry_repository.docker_repo.location}-docker.pkg.dev/${var.gcp_project_id}/${google_artifact_registry_repository.docker_repo.repository_id}/${var.gcp_service_name}:$SHORT_SHA"]
  }
}
