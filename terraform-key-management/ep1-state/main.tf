# 1편: sensitive는 화면 가림일 뿐, state에는 평문으로 남습니다.
terraform {
  required_version = ">= 1.5.0"
  backend "gcs" {
    bucket = "my-tfstate-bucket" # 버전관리 + uniform bucket-level access 권장
    prefix = "prod/app"
  }
}

variable "db_password" {
  type      = string
  sensitive = true # plan/apply 출력에서만 가려짐. state에는 기록됨
  # default를 코드에 적지 마세요. TF_VAR_db_password 환경변수나
  # Secret Manager 조회로 주입하세요.
}

# 생성형 시크릿도 state에 남습니다.
resource "random_password" "db" {
  length  = 24
  special = true
}

output "db_password_hint" {
  value     = "비밀번호는 Secret Manager에서 조회하세요"
  sensitive = false
}
