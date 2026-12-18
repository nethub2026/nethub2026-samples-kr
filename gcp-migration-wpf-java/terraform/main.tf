# Cloud Run + Cloud SQL 기본 예시 (교육용)
resource "google_cloud_run_v2_service" "server" {
  name     = "server"
  location = "asia-northeast1"
  template {
    containers { image = var.image }
    scaling { min_instance_count = 0; max_instance_count = 10 }
  }
}
resource "google_sql_database_instance" "db" {
  name             = "app-db"
  region           = "asia-northeast1"
  database_version = "POSTGRES_15"
  settings { tier = "db-custom-2-7680"; backup_configuration { enabled = true; point_in_time_recovery_enabled = true } }
}
variable "image" { type = string }
