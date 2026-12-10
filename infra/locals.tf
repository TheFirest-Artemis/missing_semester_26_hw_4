data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

locals {
  ssh_public_key = trimspace(file("${path.module}/../.ssh/hw4.pub"))
}
