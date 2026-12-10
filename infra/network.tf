resource "yandex_vpc_network" "main" {
  name = "${var.prefix}-net"
}

resource "yandex_vpc_subnet" "main" {
  name = "${var.prefix}-subnet-${var.zone}"
  zone = var.zone
  network_id = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr]
  route_table_id = yandex_vpc_route_table.nat.id
}

resource "yandex_vpc_subnet" "bastion" {
  name = "${var.prefix}-subnet-bastion"
  zone = var.zone
  network_id = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_gateway" "nat" {
  name = "${var.prefix}-nat"
  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "nat" {
  name = "${var.prefix}-rt-nat"
  network_id = yandex_vpc_network.main.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id = yandex_vpc_gateway.nat.id
  }
}

resource "yandex_vpc_security_group" "alb" {
  name = "${var.prefix}-sg-alb"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol = "TCP"
    port = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "app" {
  name = "${var.prefix}-sg-app"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol = "TCP"
    port = 8080
    security_group_id = yandex_vpc_security_group.alb.id
  }

  ingress {
    protocol = "TCP"
    port = 22
    security_group_id = yandex_vpc_security_group.bastion.id
  }

  egress {
    protocol = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "bastion" {
  name = "${var.prefix}-sg-bastion"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol = "TCP"
    port = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  egress {
    protocol = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
