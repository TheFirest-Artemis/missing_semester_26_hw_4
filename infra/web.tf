resource "yandex_compute_instance" "web" {
  count = 2
  name = "${var.prefix}-web-${count.index + 1}"
  hostname = "${var.prefix}-web-${count.index + 1}"
  platform_id = "standard-v3"
  zone = var.zone

  resources {
    cores = var.vm_cores
    memory = var.vm_memory
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size = 10
      type = count.index == 1 ? "network-ssd" : "network-hdd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.main.id
    nat = false
    security_group_ids = [yandex_vpc_security_group.app.id]
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = {
    ssh-keys = "ubuntu:${local.ssh_public_key}"
    user-data = templatefile("${path.module}/templates/web-init.yaml.tftpl", {
      image = var.web_image
      instance_name = "web-${count.index + 1}"
    })
  }
}

resource "yandex_alb_target_group" "web" {
  name = "${var.prefix}-web-tg"

  target {
    ip_address = yandex_compute_instance.web[0].network_interface[0].ip_address
    subnet_id = yandex_vpc_subnet.main.id
  }

  target {
    ip_address = yandex_compute_instance.web[1].network_interface[0].ip_address
    subnet_id = yandex_vpc_subnet.main.id
  }
}

resource "yandex_alb_backend_group" "web" {
  name = "${var.prefix}-web-bg"

  http_backend {
    name = "web"
    weight = 1
    port = 8080
    target_group_ids = [yandex_alb_target_group.web.id]

    healthcheck {
      healthcheck_port = 8080
      timeout = "1s"
      interval = "2s"
      healthy_threshold = 2
      unhealthy_threshold = 2

      http_healthcheck {
        path = "/health"
      }
    }
  }
}

resource "yandex_alb_http_router" "main" {
  name = "${var.prefix}-router"
}

resource "yandex_alb_virtual_host" "main" {
  name = "${var.prefix}-vhost"
  http_router_id = yandex_alb_http_router.main.id

  route {
    name = "web"

    http_route {
      http_match {
        path {
          prefix = "/"
        }
      }

      http_route_action {
        backend_group_id = yandex_alb_backend_group.web.id
      }
    }
  }
}

resource "yandex_alb_load_balancer" "main" {
  name = "${var.prefix}-alb"
  network_id = yandex_vpc_network.main.id
  security_group_ids = [yandex_vpc_security_group.alb.id]

  allocation_policy {
    location {
      zone_id = var.zone
      subnet_id = yandex_vpc_subnet.main.id
    }
  }

  listener {
    name = "http"

    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }

    http {
      handler {
        http_router_id = yandex_alb_http_router.main.id
      }
    }
  }
}
