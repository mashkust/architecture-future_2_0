variable "sa_key_file" {
  description = "Путь к JSON-файлу авторизованного ключа сервисного аккаунта"
  type        = string
  sensitive   = true
}

variable "cloud_id" {
  description = "Идентификатор облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "Идентификатор каталога Yandex Cloud"
  type        = string
}

variable "zone" {
  description = "Зона доступности для развёртывания ресурсов"
  type        = string
  default     = "ru-central1-a"
}

variable "network_name" {
  description = "Базовое имя VPC-сети и производных ресурсов"
  type        = string
  default     = "future20-network"
}

variable "public_subnet_cidr" {
  description = "CIDR публичной подсети"
  type        = string
  default     = "10.10.0.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR приватной подсети"
  type        = string
  default     = "10.10.1.0/24"
}

variable "admin_cidr" {
  description = "CIDR, с которого разрешён SSH-доступ к инфраструктуре"
  type        = string
}

variable "vm_image_id" {
  description = "Идентификатор образа ОС для виртуальных машин (Ubuntu 22.04 LTS)"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Путь к публичному SSH-ключу для доступа к VM"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "portal_vm" {
  description = "Параметры VM портала самообслуживания (минимальные для учебной квоты 2 vCPU; в production — 2 vCPU / 4 ГБ / 20 ГБ)"
  type = object({
    cores     = number
    memory    = number
    disk_size = number
  })
  default = {
    cores     = 2
    memory    = 2
    disk_size = 8
  }
}

# В production облако роадмапа (Task3) разворачивает 4 VM:
# портал 2 vCPU/4 ГБ, шина 2 vCPU/4 ГБ, витрина 4 vCPU/8 ГБ, ИИ 4 vCPU/8 ГБ.
# В учебном облаке квота зоны ru-central1-a ограничивает суммарные 2 vCPU
# (платформы допускают только чётное число ядер), поэтому демо-конфигурация
# содержит одну VM, а остальные компоненты можно добавить, сняв ограничения.

variable "dwh_disk_size" {
  description = "Размер отдельного диска данных витрины, ГБ (в production — 50)"
  type        = number
  default     = 1
}

variable "dwh_disk_type" {
  description = "Тип диска данных витрины (HDD — квота учебного облака на SSD ограничена)"
  type        = string
  default     = "network-hdd"
}

variable "backup_retention_days" {
  description = "Глубина хранения ежедневных снапшотов диска витрины"
  type        = number
  default     = 7
}

variable "pg_preset_id" {
  description = "Класс хоста Managed PostgreSQL (в production — s2.small; в учебном облаке проверен b1.medium)"
  type        = string
  default     = "b1.medium"
}

variable "pg_disk_type" {
  description = "Тип диска Managed PostgreSQL (в production — network-ssd; в учебном облаке проверен network-hdd)"
  type        = string
  default     = "network-hdd"
}

variable "pg_disk_size" {
  description = "Размер диска Managed PostgreSQL, ГБ (в production — 20)"
  type        = number
  default     = 10
}

variable "pg_db_name" {
  description = "Имя базы данных аналитической витрины"
  type        = string
  default     = "analytics_mart"
}

variable "pg_user" {
  description = "Имя пользователя Managed PostgreSQL"
  type        = string
  default     = "analytics_admin"
}

variable "pg_password" {
  description = "Пароль пользователя Managed PostgreSQL"
  type        = string
  sensitive   = true
}