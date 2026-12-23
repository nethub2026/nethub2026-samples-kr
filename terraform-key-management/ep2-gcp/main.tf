# 2편: 서비스 계정 JSON 키 없이 GCP 인증하기
# 로컬: gcloud auth application-default login (ADC)
# CI: GitHub Actions OIDC + Workload Identity Federation
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
  backend "gcs" {
    bucket = "my-tfstate-bucket"
    prefix = "prod/gcp"
  }
}

provider "google" {
  project = "my-project-id"
  region  = "asia-northeast3"
  # credentials = file("key.json")  # <-- 이렇게 하지 마세요
  # impersonate_service_account = "terraform@my-project-id.iam.gserviceaccount.com"
}

# 시크릿 값 자체는 Secret Manager에, 암호화 키는 Cloud KMS에 둡니다.
data "google_secret_manager_secret_version" "db_password" {
  secret = "db-password"
}
