output "network_id" {
  description = "Идентификатор VPC-сети"
  value       = yandex_vpc_network.future20.id
}

output "public_subnet_id" {
  description = "Идентификатор публичной подсети"
  value       = yandex_vpc_subnet.public.id
}

output "private_subnet_id" {
  description = "Идентификатор приватной подсети"
  value       = yandex_vpc_subnet.private.id
}

output "public_security_group_id" {
  description = "Идентификатор группы безопасности публичных компонентов"
  value       = yandex_vpc_security_group.public_sg.id
}

output "private_security_group_id" {
  description = "Идентификатор группы безопасности приватных компонентов"
  value       = yandex_vpc_security_group.private_sg.id
}

output "portal_external_ip" {
  description = "Публичный IP-адрес портала самообслуживания (точка входа для бизнес-пользователей)"
  value       = yandex_compute_instance.portal.network_interface[0].nat_ip_address
}

output "portal_internal_ip" {
  description = "Внутренний IP-адрес портала самообслуживания"
  value       = yandex_compute_instance.portal.network_interface[0].ip_address
}

output "dwh_data_disk_id" {
  description = "Идентификатор диска данных витрины"
  value       = yandex_compute_disk.dwh_data.id
}

output "dwh_backup_schedule_id" {
  description = "Идентификатор расписания снапшотов диска витрины"
  value       = yandex_compute_snapshot_schedule.dwh_backups.id
}

output "analytics_pg_cluster_id" {
  description = "Идентификатор кластера Managed PostgreSQL (аналитическая витрина)"
  value       = yandex_mdb_postgresql_cluster.analytics.id
}

output "analytics_pg_host_fqdn" {
  description = "FQDN хоста аналитической витрины для подключения из портала и ETL"
  value       = yandex_mdb_postgresql_cluster.analytics.host[0].fqdn
}