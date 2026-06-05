terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "3.6.2"
    }
  }
}

provider "docker" {
  host = "unix:///run/user/1001/podman/podman.sock"
}

resource "docker_image" "pywebsrv" {
  name         = "alikyi/simple-py-webserver:latest"
  keep_locally = false
}

resource "docker_container" "pywebsrv" {
  image = docker_image.pywebsrv.image_id
  name  = var.web-service-variable
  ports {
    internal = 8000
    external = 8080
  }
}
