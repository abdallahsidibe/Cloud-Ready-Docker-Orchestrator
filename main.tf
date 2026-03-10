terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 3.0.2"
    }
  }
}

provider "docker" {}

# ----------------------------
# Network for inter-container DNS
# ----------------------------
resource "docker_network" "app_net" {
  name = var.network_name
}

# ----------------------------
# Persistent volume for PostgreSQL
# ----------------------------
resource "docker_volume" "postgres_data" {
  name = var.postgres_volume_name
}

# ----------------------------
# Pull images (explicit for reproducibility)
# ----------------------------
resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = false
}

resource "docker_image" "node" {
  name         = var.backend_image
  keep_locally = false
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = false
}

# ----------------------------
# PostgreSQL container
# ----------------------------
resource "docker_container" "postgres" {
  name  = var.postgres_container_name
  image = docker_image.postgres.image_id

  # Do not publish the port to host; accessible within the app network
  # If you need host access for debugging, add a ports block here.

  env = [
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=${var.db_name}",
  ]

  mounts {
    target = "/var/lib/postgresql/data"
    type   = "volume"
    source = docker_volume.postgres_data.name
  }

  networks_advanced {
    name    = docker_network.app_net.name
    aliases = ["postgres"]
  }

  restart = "unless-stopped"
}

# ----------------------------
# Backend container (Node.js)
# ----------------------------
# For demonstration, we run a minimal Node HTTP server on port 3000
# You can replace this with your own application image and command.
resource "docker_container" "backend" {
  name  = var.backend_container_name
  image = docker_image.node.image_id

  command = [
    "node",
    "-e",
    "require('http').createServer((req,res)=>{res.writeHead(200,{'Content-Type':'application/json'});res.end(JSON.stringify({service:'backend', ok:true, path:req.url}))}).listen(${var.backend_port}, '0.0.0.0')"
  ]

  env = [
    # Example connection info the app could use if it connected to Postgres
    # (Our demo server does not use it, but these are conventional vars.)
    "DB_HOST=postgres",
    "DB_PORT=5432",
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "DB_NAME=${var.db_name}",
    "PORT=${var.backend_port}",
  ]

  # Expose only inside the Docker network; do not publish to host
  # To publish for local testing bypassing Nginx, uncomment below
  # ports {
  #   internal = var.backend_port
  #   external = var.backend_host_port
  # }

  networks_advanced {
    name    = docker_network.app_net.name
    aliases = ["backend"]
  }

  depends_on = [docker_container.postgres]
  restart    = "unless-stopped"
}

# ----------------------------
# Nginx reverse proxy
# ----------------------------
# Mount a local nginx.conf that proxies / to http://backend:3000
resource "docker_container" "nginx" {
  name  = var.nginx_container_name
  image = docker_image.nginx.image_id

  # Publish Nginx to the host
  ports {
    internal = 80
    external = var.nginx_host_port
  }

  # Bind-mount the provided nginx.conf into the container
  mounts {
    target = "/etc/nginx/conf.d/default.conf"
    type   = "bind"
    source = "${abspath(path.module)}/nginx.conf"
    read_only = true
  }

  networks_advanced {
    name    = docker_network.app_net.name
    aliases = ["nginx"]
  }

  depends_on = [
    docker_container.backend,
  ]

  restart = "unless-stopped"
}
