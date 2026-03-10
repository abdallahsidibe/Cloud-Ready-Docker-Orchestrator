# ----------------------------
# Variables for Docker-based stack
# ----------------------------

# Images
variable "backend_image" {
  description = "Docker image for the backend (Node.js)"
  type        = string
  default     = "node:18-alpine"
}

variable "postgres_image" {
  description = "Docker image for PostgreSQL"
  type        = string
  default     = "postgres:latest"
}

variable "nginx_image" {
  description = "Docker image for Nginx"
  type        = string
  default     = "nginx:latest"
}

# Network & volume names
variable "network_name" {
  description = "Name of the Docker network used by the stack"
  type        = string
  default     = "app_net"
}

variable "postgres_volume_name" {
  description = "Name of the volume to persist PostgreSQL data"
  type        = string
  default     = "postgres_data"
}

# Container names
variable "backend_container_name" {
  description = "Name of the backend container"
  type        = string
  default     = "backend"
}

variable "postgres_container_name" {
  description = "Name of the postgres container"
  type        = string
  default     = "postgres"
}

variable "nginx_container_name" {
  description = "Name of the nginx container"
  type        = string
  default     = "nginx"
}

# Ports
variable "backend_port" {
  description = "Internal port the backend listens on inside the container"
  type        = number
  default     = 3000
}

variable "nginx_host_port" {
  description = "Host port exposed by Nginx (maps to container port 80)"
  type        = number
  default     = 8080
}

# Database credentials (sensitive)
variable "db_user" {
  description = "Database username"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Database password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Database name"
  type        = string
  sensitive   = true
}
