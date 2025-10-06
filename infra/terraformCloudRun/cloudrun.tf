# Define variables locales para reutilizar valores y evitar errores.
locals {
  project_id = "finopsdemo-474122"
  image_name = "us-central1-docker.pkg.dev/${local.project_id}/finops-repo/hello-finops:1.0"
}

# Proveedor de Google Cloud.
provider "google" {
  project = local.project_id
  region  = "us-central1"
}

# Habilitación de la API de Cloud Run.
resource "google_project_service" "cloudrun_api" {
  project            = local.project_id
  service            = "run.googleapis.com"
  disable_on_destroy = false
}

# Servicio de Cloud Run que despliega el contenedor.
resource "google_cloud_run_v2_service" "app_service" {
  project  = local.project_id
  name     = "servicio-app-cloudrun"
  location = "us-central1"

  template {
    containers {
      image = local.image_name
      ports {
        container_port = 8080
      }
    }
  }
  
  depends_on = [google_project_service.cloudrun_api]
}

# Política IAM para permitir invocación pública.
resource "google_cloud_run_service_iam_member" "allow_public" {
  project  = google_cloud_run_v2_service.app_service.project
  location = google_cloud_run_v2_service.app_service.location
  service  = google_cloud_run_v2_service.app_service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Salida con la URL del servicio desplegado.
output "cloud_run_url" {
  description = "URL del servicio desplegado en Cloud Run"
  value       = google_cloud_run_v2_service.app_service.uri
}