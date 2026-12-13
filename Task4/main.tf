terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.112.0"
    }
  }
}

provider "yandex" {
  service_account_key_file = var.sa_key_file
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.zone
}

# --- Сеть и маршрутизация ---

resource "yandex_vpc_network" "future20" {
  name        = var.network_name
  description = "VPC холдинга «Будущее 2.0»"
}

resource "yandex_vpc_subnet" "public" {
  name           = "${var.network_name}-public"
  description    = "Публичная подсеть: портал самообслуживания"
  zone           = var.zone
  network_id     = yandex_vpc_network.future20.id
  v4_cidr_blocks = [var.public_subnet_cidr]
}

resource "yandex_vpc_subnet" "private" {
  name           = "${var.network_name}-private"
  description    = "Приватная подсеть: доменная шина, витрина данных, ИИ-сервисы"
  zone           = var.zone
  network_id     = yandex_vpc_network.future20.id
  v4_cidr_blocks = [var.private_subnet_cidr]
}

# NAT-шлюз не используется: в учебном облаке создание шлюзов запрещено
# (ограничение облачной организации), поэтому все VM получают внешние IP,
# а доступ наружу/внутрь контролируется группами безопасности.

# --- Группы безопасности ---

resource "yandex_vpc_security_group" "public_sg" {
  name        = "${var.network_name}-sg-public"
  description = "Правила для публичных компонентов (портал)"
  network_id  = yandex_vpc_network.future20.id

  ingress {
    protocol       = "TCP"
    description    = "HTTPS портала для бизнес-пользователей"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP портала (редирект на HTTPS)"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH для администрирования"
    port           = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  egress {
    protocol       = "ANY"
    description    = "Исходящий трафик"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "private_sg" {
  name        = "${var.network_name}-sg-private"
  description = "Правила для приватных компонентов (шина, витрина, ИИ)"
  network_id  = yandex_vpc_network.future20.id

  ingress {
    protocol       = "TCP"
    description    = "SSH для администрирования"
    port           = 22
    v4_cidr_blocks = [var.admin_cidr]
  }

  ingress {
    protocol       = "TCP"
    description    = "Внутренний трафик между компонентами холдинга"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = [var.public_subnet_cidr, var.private_subnet_cidr]
  }

  egress {
    protocol       = "ANY"
    description    = "Исходящий трафик через NAT-шлюз"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

# --- Диск витрины данных и расписание резервного копирования ---

resource "yandex_compute_disk" "dwh_data" {
  name        = "${var.network_name}-dwh-data"
  description = "Данные аналитической витрины (независимо от boot-диска)"
  zone        = var.zone
  size        = var.dwh_disk_size
  type        = var.dwh_disk_type
}

resource "yandex_compute_snapshot_schedule" "dwh_backups" {
  name        = "${var.network_name}-dwh-backups"
  description = "Ежедневные снапшоты диска витрины данных"
  schedule_policy {
    expression = "0 2 * * *"
  }
  snapshot_count = var.backup_retention_days
  disk_ids       = [yandex_compute_disk.dwh_data.id]
}

# --- Виртуальные машины ---
# В учебном облаке квота зоны ru-central1-a — максимум 2 vCPU суммарно
# (платформы допускают только чётные количества ядер), поэтому демо-набор
# состоит из одной VM (портал). Реальные размеры всех 4 VM (портал, шина,
# витрина, ИИ) и дисков из роадмапа Task3 — см. комментарии в terraform.tfvars;
# здесь используются минимальные значения, чтобы пример развернулся в квоте.

resource "yandex_compute_instance" "portal" {
  name        = "${var.network_name}-portal"
  description = "Портал самообслуживания отчётности (публичная подсеть)"
  zone        = var.zone

  resources {
    cores  = var.portal_vm.cores
    memory = var.portal_vm.memory
  }

  boot_disk {
    initialize_params {
      image_id = var.vm_image_id
      size     = var.portal_vm.disk_size
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    security_group_ids = [yandex_vpc_security_group.public_sg.id]
    nat                = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }
}

# --- Управляемый PostgreSQL (аналитическая витрина) ---

resource "yandex_mdb_postgresql_cluster" "analytics" {
  name                = "${var.network_name}-analytics-pg"
  description         = "Аналитическая витрина для портала самообслуживания"
  environment         = "PRODUCTION"
  network_id          = yandex_vpc_network.future20.id
  security_group_ids  = [yandex_vpc_security_group.private_sg.id]
  deletion_protection = false # для учебного облака (чтобы работал tf destroy); в production — true

  config {
    version = "16"
    resources {
      resource_preset_id = var.pg_preset_id
      disk_type_id       = var.pg_disk_type
      disk_size          = var.pg_disk_size
    }
  }

  host {
    zone      = var.zone
    subnet_id = yandex_vpc_subnet.private.id
  }
}

resource "yandex_mdb_postgresql_database" "analytics_mart" {
  cluster_id = yandex_mdb_postgresql_cluster.analytics.id
  name       = var.pg_db_name
  owner      = var.pg_user

  # База создаётся с владельцем-пользователем, поэтому он должен существовать раньше.
  depends_on = [yandex_mdb_postgresql_user.analytics_admin]
}

resource "yandex_mdb_postgresql_user" "analytics_admin" {
  cluster_id = yandex_mdb_postgresql_cluster.analytics.id
  name       = var.pg_user
  password   = var.pg_password
  # Права на базу analytics_mart пользователь получает как её владелец (owner
  # задаётся у базы), которое создаётся ниже с depends_on на этого пользователя.
}