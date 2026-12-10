resource "yandex_compute_instance" "bastion" {
  name = "${var.prefix}-bastion"
  hostname = "${var.prefix}-bastion"
  platform_id = "standard-v3"
  zone = var.zone
  allow_stopping_for_update = true

  resources {
    cores = var.vm_cores
    memory = var.vm_memory
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size = 10
      type = "network-hdd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.bastion.id
    nat = true
    security_group_ids = [yandex_vpc_security_group.bastion.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${local.ssh_public_key}"
    user-data = <<-EOF
      #cloud-config
      runcmd:
        - mkdir -p /home/ubuntu/.ssh
        - echo "${local.ssh_public_key}" > /home/ubuntu/.ssh/authorized_keys
        - chown -R ubuntu:ubuntu /home/ubuntu/.ssh
        - chmod 700 /home/ubuntu/.ssh
        - chmod 600 /home/ubuntu/.ssh/authorized_keys
    EOF
  }
}
