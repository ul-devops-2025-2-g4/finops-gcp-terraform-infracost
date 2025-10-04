# Define variables locales para reutilizar valores y evitar errores.
locals {
  project_id = "finopsdemo-474122"
  image_name = "us-central1-docker.pkg.dev/${local.project_id}/finops-repo/hello-finops:1.0"
}

# Proveedor de Google Cloud: define el proyecto y la ubicación por defecto.
provider "google" {
  project = local.project_id
  region  = "us-central1"
  zone    = "us-central1-a"
}

# Activación de las APIs requeridas por la infraestructura.
resource "google_project_service" "apis" {
  for_each = toset([
    "compute.googleapis.com",
    "artifactregistry.googleapis.com",
  ])
  project            = local.project_id
  service            = each.key
  disable_on_destroy = false
}

# Red VPC en modo "auto" para simplicidad.
resource "google_compute_network" "vpc_network" {
  name                    = "finops-gce-network"
  auto_create_subnetworks = true
  project                 = local.project_id
  depends_on              = [google_project_service.apis]
}

# Regla de firewall para permitir tráfico HTTP/8080.
resource "google_compute_firewall" "allow_http" {
  name    = "allow-http-finops"
  network = google_compute_network.vpc_network.name
  project = local.project_id
  allow {
    protocol = "tcp"
    ports    = ["80", "8080"]
  }
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server"]
}

# Instancia GCE que ejecuta el contenedor Docker.
resource "google_compute_instance" "vm_container" {
  project      = local.project_id
  name         = "vm-app-gce"
  machine_type = "e2-standard-2"
  zone         = "us-central1-a"
  tags         = ["http-server"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      size  = 40
      type  = "pd-balanced"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.id
    access_config {}
  }

  # Script de inicio que instala Docker y ejecuta el contenedor correcto.
  metadata_startup_script = <<-EOT
    #!/bin/bash
    set -euo pipefail
    apt-get update
    apt-get install -y docker.io apt-transport-https ca-certificates curl gnupg
    
    # Instala gcloud CLI para la autenticación
    curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key add -
    echo "deb https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list
    apt-get update && apt-get install -y google-cloud-sdk
    
    # Autenticación de Docker contra Artifact Registry.
    gcloud auth configure-docker us-central1-docker.pkg.dev -q

    # Ejecución del contenedor de la aplicación.
    docker run -d -p 8080:8080 --rm ${local.image_name}
  EOT

  service_account {
    scopes = ["cloud-platform"]
  }

  depends_on = [google_compute_firewall.allow_http]
}

# Salida con la IP pública de la instancia.
output "gce_instance_ip" {
  description = "IP externa de la instancia de GCE"
  value       = google_compute_instance.vm_container.network_interface[0].access_config[0].nat_ip
}