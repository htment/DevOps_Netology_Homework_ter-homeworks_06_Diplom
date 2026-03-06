# Сеть
resource "yandex_vpc_network" "net" {
  name = "app-network"
}

# Подсеть
resource "yandex_vpc_subnet" "subnet" {
  name           = "app-subnet"
  zone           = var.vpc_zone
  network_id     = yandex_vpc_network.net.id
  v4_cidr_blocks = [var.vpc_cidr]
}

# Группа безопасности
resource "yandex_vpc_security_group" "sg" {
  name       = "app-sg"
  network_id = yandex_vpc_network.net.id

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }
  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }
  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

# База данных MySQL
resource "yandex_mdb_mysql_cluster" "db" {
  name        = "app-mysql"
  environment = "PRODUCTION"
  network_id  = yandex_vpc_network.net.id
  version     = "8.0"

  resources {
    resource_preset_id = "s2.micro"
    disk_type_id       = "network-ssd"
    disk_size          = 10
  }

  host {
    zone             = var.default_zone
    subnet_id        = yandex_vpc_subnet.subnet.id
    assign_public_ip = false
  }

  database { name = "appdb" }
  user {
    name     = "appuser"
    password = var.db_password
    permission {
      database_name = "appdb"
      roles         = ["ALL"]
    }
  }
}

# Container Registry
resource "yandex_container_registry" "registry" {
  name = "app-registry"
}

# Lockbox секрет
resource "yandex_lockbox_secret" "secret" {
  name = "db-secret"
}
resource "yandex_lockbox_secret_version" "version" {
  secret_id = yandex_lockbox_secret.secret.id
  entries {
    key        = "db_password"
    text_value = var.db_password
  }
}

# Сервисный аккаунт для VM
resource "yandex_iam_service_account" "vm_sa" {
  name = "vm-sa"
}

# Права на Lockbox
resource "yandex_resourcemanager_folder_iam_member" "vm_sa_lockbox" {
  folder_id = var.folder_id
  role      = "lockbox.payloadViewer"
  member    = "serviceAccount:${yandex_iam_service_account.vm_sa.id}"
}

# Права на Container Registry
resource "yandex_resourcemanager_folder_iam_member" "vm_sa_registry" {
  folder_id = var.folder_id
  role      = "container-registry.images.pusher"
  member    = "serviceAccount:${yandex_iam_service_account.vm_sa.id}"
}

# Виртуальная машина
resource "yandex_compute_instance" "vm" {
  name        = "app-vm"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id # Ubuntu 22.04 LTS
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.subnet.id
    security_group_ids = [yandex_vpc_security_group.sg.id]
    nat                = true
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init.tpl", {
      registry_id = yandex_container_registry.registry.id
      db_host     = yandex_mdb_mysql_cluster.db.host[0].fqdn
      db_name     = "appdb"
      db_user     = "appuser"
      lockbox_id  = yandex_lockbox_secret.secret.id
      db_password = var.db_password
      port        = 80
      module_path = path.module
    })
    ssh-keys = "ubuntu:${file(var.ssh_key_path)}"
  }

  service_account_id = yandex_iam_service_account.vm_sa.id
}