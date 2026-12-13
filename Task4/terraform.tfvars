# Учётные данные в файлы НЕ пишем — задаём переменными окружения перед запуском
#   export TF_VAR_cloud_id="<id облака>"
#   export TF_VAR_folder_id="<id каталога>"
#   export TF_VAR_pg_password="<пароль БД>"
#   export TF_VAR_sa_key_file="/key.json"   (путь внутри Docker, см. функцию tf в README)
# Подробнее: README.mdx, шаг 1.

zone       = "ru-central1-a"
admin_cidr = "0.0.0.0/0"

network_name        = "future20-network"
public_subnet_cidr  = "10.10.0.0/24"
private_subnet_cidr = "10.10.1.0/24"

# Актуальный образ Ubuntu 22.04 LTS (v20261207) из каталога образов Yandex Cloud;
# минимальный размер boot-диска для него — 8 ГБ.
vm_image_id = "fd80esghkdgllqnqvf9a"
# ssh_public_key_path: "/key.pub" — путь ВНУТРИ Docker-контейнера (файл монтируется туда функцией tf).
ssh_public_key_path = "/key.pub"

# Минимальные размеры для учебного облака.
# Реальные размеры из роадмапа - в комментариях ниже.
portal_vm = {
  cores     = 2
  memory    = 2 # в production: 4
  disk_size = 8 # в production: 20
}
# Остальные VM (шина 2/4/20, витрина 4/8/30, ИИ 4/8/40) не создаются в демо:
# они не помещаются в квоту vCPU учебного облака.

dwh_disk_size         = 1 # в production: 50
dwh_disk_type         = "network-hdd"
backup_retention_days = 2 # в production: 7

pg_preset_id = "b1.medium"   # в production: s2.small
pg_disk_type = "network-hdd" # в production: network-ssd
pg_disk_size = 10            # в production: 20
pg_db_name   = "analytics_mart"
pg_user      = "analytics_admin"
# pg_password задаётся через окружение: export TF_VAR_pg_password="..."