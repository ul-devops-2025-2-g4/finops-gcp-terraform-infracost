resource "google_compute_instance" "demo" {
  name         = "izipay-gce-demo"
  machine_type = "e2-micro"
  zone         = "${var.region}-a"
  labels       = var.labels

  boot_disk { initialize_params { image = "debian-cloud/debian-12" } }

  network_interface {
    network = "default"
    access_config {} # IP externa
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    apt-get update -y && apt-get install -y curl
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    apt-get install -y nodejs
    # placeholder de despliegue (descargar artefacto desde registry)
  EOT
}
