output "alb_public_ip" {
  value = yandex_alb_load_balancer.main.listener[0].endpoint[0].address[0].external_ipv4_address[0].address
}

output "web_private_ips" {
  value = yandex_compute_instance.web[*].network_interface[0].ip_address
}

output "bastion_public_ip" {
  value = yandex_compute_instance.bastion.network_interface[0].nat_ip_address
}
