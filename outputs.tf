# ----------------------------
# Outputs
# ----------------------------

# Primary entrypoint URL exposed by Nginx on the host
output "nginx_url" {
  description = "URL to access the application via Nginx on the host"
  value       = "http://localhost:${var.nginx_host_port}"
}

# Exposed host port for Nginx
output "nginx_host_port" {
  description = "Host port mapped to Nginx container port 80"
  value       = var.nginx_host_port
}

# Internal service DNS names on the Docker network
output "service_dns" {
  description = "DNS names to use for inter-service communication on the app network"
  value = {
    backend  = "backend:${var.backend_port}"
    postgres = "postgres:5432"
  }
}

# Container identifiers (useful for docker exec)
output "container_names" {
  description = "Container names for quick docker exec access"
  value = {
    nginx    = docker_container.nginx.name
    backend  = docker_container.backend.name
    postgres = docker_container.postgres.name
  }
}

# Docker network name
output "network_name" {
  description = "Name of the Docker network used by the stack"
  value       = docker_network.app_net.name
}

# Container IP addresses on the custom network (may be empty until after apply)
output "service_ips" {
  description = "Container IP addresses on the app network (best-effort; may change on restart)"
  value = {
    nginx    = try(docker_container.nginx.network_data[0].ip_address, null)
    backend  = try(docker_container.backend.network_data[0].ip_address, null)
    postgres = try(docker_container.postgres.network_data[0].ip_address, null)
  }
  sensitive = false
}
