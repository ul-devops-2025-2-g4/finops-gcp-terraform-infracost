# Proveedor de Google Cloud: fija proyecto y región por defecto para la creación de recursos.
provider "google" {
  project = "finops-473523"
  region  = "us-central1"
}

# Habilitación explícita de la API de Cloud Run v2; se conserva activa al destruir el stack.
resource "google_project_service" "cloudrun_api" {
  project            = "finops-473523"
  service            = "run.googleapis.com"
  disable_on_destroy = false
}

# Servicio de Cloud Run (2ª generación) que orquesta la ejecución del contenedor en us-central1.
resource "google_cloud_run_v2_service" "app_service" {
  project  = "finops-473523"
  name     = "servicio-app-cloudrun"
  location = "us-central1"

  # Especificación del contenedor a ejecutar en la plataforma gestionada.
  template {
    containers {
      # Imagen en Artifact Registry con ruta completa: región/proyecto/repositorio/imagen:tag.
      image = "us-central1-docker.pkg.dev/finops-473523/finops-repo/finops-app:latest"
      
      ports {
        # Puerto interno que expone la aplicación dentro del contenedor (Cloud Run enrutará hacia él).
        container_port = 8080
      }
    }
  }
  
  # Orden de provisión: asegura que la API esté habilitada antes de crear el servicio.
  depends_on = [google_project_service.cloudrun_api]
}

# Política IAM: concede invocación pública (allUsers). Úsese con criterio; en producción considerar autenticación.
resource "google_cloud_run_service_iam_member" "allow_public" {
  project  = google_cloud_run_v2_service.app_service.project
  location = google_cloud_run_v2_service.app_service.location
  service  = google_cloud_run_v2_service.app_service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Salida operativa: URL del servicio desplegado para validaciones y consumo por otros módulos/pipelines.
output "cloud_run_url" {
  description = "URL del servicio desplegado en Cloud Run"
  value       = google_cloud_run_v2_service.app_service.uri
}