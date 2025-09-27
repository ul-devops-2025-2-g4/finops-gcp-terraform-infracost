resource "google_cloud_run_v2_service" "demo" {
  name     = "izipay-cr-demo"
  location = var.region
  labels   = var.labels

  template {
    containers {
      image = "us-docker.pkg.dev/${var.project_id}/containers/izipay-finops-app:0.1.0"
      env {
        name  = "PORT"
        value = "3000"
      }
      env { name = "APP_NAME"    value = "izipay-finops-app" }
      env { name = "COST_CENTER" value = var.labels["cost_center"] }
      env { name = "ENVIRONMENT" value = var.labels["environment"] }
      ports { container_port = 3000 }
    }
  }
  ingress = "INGRESS_TRAFFIC_ALL"
}
