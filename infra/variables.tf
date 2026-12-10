variable "cloud_id" {
  type = string
}

variable "folder_id" {
  type = string
}

variable "zone" {
  type = string
  default = "ru-central1-a"
}

variable "prefix" {
  type = string
  default = "hw4"
}

variable "subnet_cidr" {
  type = string
  default = "10.10.0.0/24"
}

variable "admin_cidr" {
  type = string
  default = "0.0.0.0/0"
}

variable "vm_cores" {
  type = number
  default = 2
}

variable "vm_memory" {
  type = number
  default = 1
}

variable "web_image" {
  type = string
  default = "cr.yandex/crpnt321eg8cp4nfqpo0/cloud-hw4-web@sha256:a9b522db163bc8ec68d9fd91f5cde481109f737d81276914f66dc7ddd2f4294a"
}
