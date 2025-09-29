# Proveedor de Google Cloud: define el proyecto y la ubicación por defecto para todos los recursos.
# Mantener estos valores coherentes evita repetirlos y reduce errores de configuración por región/zona.
provider "google" {
  project = "finops-473523"
  region  = "us-central1"
  zone    = "us-central1-a"
}

# Activación explícita de APIs mínimas requeridas por esta infraestructura.
# Mantener 'disable_on_destroy = false' evita que al destruir el stack se deshabiliten APIs críticas del proyecto.
resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "artifactregistry.googleapis.com",
  ])
  project            = "finops-473523"
  service            = each.key
  disable_on_destroy = false
}

# Red VPC administrada por Terraform en modo "auto" (subredes regionales creadas automáticamente).
# 'depends_on' asegura que las APIs estén habilitadas antes de crear recursos de red.
resource "google_compute_network" "vpc_network" {
  name                    = "finops-gce-network"
  auto_create_subnetworks = true
  project                 = "finops-473523"
  depends_on              = [google_project_service.apis]
}

# Regla de firewall para exponer HTTP/8080 a Internet.
# Uso de etiqueta 'http-server' para limitar la regla solo a instancias con esa tag.
# Nota: en producción, restrinja orígenes y considere un balanceador con HTTPS.
resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-finops"
  network = google_compute_network.vpc_network.name
  project = "finops-473523"
  allow {
    protocol = "tcp"
    ports    = ["80", "8080"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server"]
}

# Instancia GCE ligera para ejecutar un contenedor Docker (pull desde Artifact Registry).
# Tipo 'e2-micro' optimiza costo para entornos de demo/lab; valide cuotas y performance según carga.
resource "google_compute_instance" "vm_container" {
  project      = "finops-473523"
  name         = "vm-app-gce"
  machine_type = "n1-standard-1"
  zone         = "us-central1-a"
  tags         = ["http-server"]

  # Disco de arranque con imagen estable de Debian desde catálogo público de Google.

 boot_disk {
  initialize_params {
    image = "debian-cloud/debian-11"
    size  = 50 # Aumenta el tamaño a 50GB
    type  = "pd-ssd" # Cambia a un disco de estado sólido (SSD)
  }
}



  # Interfaz de red conectada a la VPC anterior y con IP pública efímera para acceso externo.
  network_interface {
    network = google_compute_network.vpc_network.id
    access_config {}
  }

  # Script de inicio: prepara la VM, instala Docker y ejecuta el contenedor publicado en Artifact Registry.
  # Consideraciones operativas:
  #  - El comando 'gcloud auth configure-docker' requiere que el SDK de Google Cloud esté instalado en la VM.
  #    Alternativas: (a) instalar gcloud en el script, (b) usar docker-credential-gcr, o (c) otorgar al SA permisos
  #    adecuados y usar acceso sin intervención con credenciales del metadato.
  #  - Asegure que la imagen exista y que la cuenta de servicio tenga rol de Artifact Registry Reader.
  #  - El servicio expone 8080 internamente; la regla de firewall ya permite 80 y 8080 hacia la instancia.
  metadata_startup_script = <<-EOT
    #!/bin/bash
    set -euo pipefail

    # Espera breve para disponibilidad de red y metadatos.
    sleep 10

    # Actualiza paquetes e instala Docker desde repositorios de Debian.
    apt-get update
    apt-get install -y docker.io

    # Autenticación de Docker contra Artifact Registry regional.
    # Requiere gcloud preinstalado o imagen pública; ajustar según estrategia de credenciales.
    gcloud auth configure-docker us-central1-docker.pkg.dev -q

    # Ejecución del contenedor de la aplicación en segundo plano mapeando el puerto 8080.
    docker run -d -p 8080:8080 --rm us-central1-docker.pkg.dev/finops-473523/finops-repo/finops-app:latest
  EOT

  # Alcance amplio para simplicidad del laboratorio. En producción, aplicar mínimo privilegio con un SA dedicado.
  service_account {
    scopes = ["cloud-platform"]
  }

  # Garantiza que la regla de firewall esté lista antes de levantar la VM para evitar ventanas de indisponibilidad.
  depends_on = [google_compute_firewall.allow_http]
}

# Salida útil para integraciones: expone la IP pública asignada a la instancia creada.
# Facilita verificación post-'apply' y consumo por otros módulos/pipelines.
output "gce_instance_ip" {
  description = "IP externa de la instancia de GCE"
  value       = google_compute_instance.vm_container.network_interface[0].access_config[0].nat_ip
}
