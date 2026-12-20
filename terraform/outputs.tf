output "eid_rush_url" {
  value       = "http://192.168.0.35:${var.base_frontend_port}/"
  description = "Live URL for the Terraform-managed Eid Rush deployment"
}

output "backend_containers" {
  value       = docker_container.backend[*].name
  description = "List of running Eid Rush backend replicas"
}
