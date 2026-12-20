resource "docker_network" "eid_rush" {
  name = "fuchka-eid-rush-net"
}

resource "docker_volume" "eid_pgdata" {
  name = "fuchka-eid-pgdata"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "backend" {
  name         = "${var.dockerhub_user}/fuchka-backend:${var.image_tag}"
  keep_locally = true
}

resource "docker_image" "frontend" {
  name         = "${var.dockerhub_user}/fuchka-frontend:${var.image_tag}"
  keep_locally = true
}

resource "docker_container" "db" {
  name  = "fuchka-eid-db"
  image = docker_image.postgres.image_id

  networks_advanced {
    name    = docker_network.eid_rush.name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.eid_pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  env = [
    "POSTGRES_USER=fuchka_user",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=fuchka_db"
  ]

  restart = "unless-stopped"
}

resource "docker_container" "backend" {
  count = var.backend_replicas
  name  = "fuchka-eid-backend-${count.index + 1}"
  image = docker_image.backend.image_id

  networks_advanced {
    name    = docker_network.eid_rush.name
    aliases = ["backend"]
  }

  env = [
    "DB_HOST=db",
    "POSTGRES_USER=fuchka_user",
    "POSTGRES_PASSWORD=${var.db_password}",
    "POSTGRES_DB=fuchka_db"
  ]

  depends_on = [docker_container.db]
  restart    = "unless-stopped"
}

resource "docker_container" "frontend" {
  name  = "fuchka-eid-frontend"
  image = docker_image.frontend.image_id

  networks_advanced {
    name = docker_network.eid_rush.name
  }

  ports {
    internal = 80
    external = var.base_frontend_port
  }

  depends_on = [docker_container.backend]
  restart    = "unless-stopped"
}
