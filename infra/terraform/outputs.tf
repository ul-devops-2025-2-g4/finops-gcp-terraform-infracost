output "gce_name"     { value = google_compute_instance.demo.name    }
output "cloud_run_id" { value = google_cloud_run_v2_service.demo.id }
