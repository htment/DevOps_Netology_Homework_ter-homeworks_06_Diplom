variable "cloud_id" {
  description = "Yandex Cloud ID"
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud Folder ID"
  type        = string
}

variable "default_zone" {
  description = "Zone"
  type        = string
  default     = "ru-central1-a"
}

variable "vpc_zone" {
  description = "VPC Zone"
  type        = string
  default     = "ru-central1-a"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  default     =  "10.10.0.0/24"
}

variable "db_password" {
  description = "MySQL password"
  type        = string
  sensitive   = true
}

variable "ssh_key_path" {
  description = "Path to SSH public key"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

# Получаем последний образ Ubuntu 22.04 LTS
data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}
