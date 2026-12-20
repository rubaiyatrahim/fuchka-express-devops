variable "dockerhub_user" {
  type        = string
  description = "Docker Hub username hosting fuchka-express images"
  default     = "rubaiyatrahim"
}

variable "image_tag" {
  type        = string
  description = "Image tag (commit SHA) to deploy"
  default     = "latest"
}

variable "db_password" {
  type        = string
  description = "PostgreSQL password for fuchka_db"
  sensitive   = true
}

variable "backend_replicas" {
  type        = number
  description = "Number of backend API containers to run during Eid Rush"
  default     = 2
}

variable "base_frontend_port" {
  type        = number
  description = "Host port for the Eid Rush frontend instance"
  default     = 8085
}
