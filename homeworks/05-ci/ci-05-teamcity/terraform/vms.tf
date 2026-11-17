locals {
  public_key = file("~/.ssh/id_ed25519.pub")

  # Пользователь для ssh на ВМ с Container Optimized Image (там ключ передаётся через cloud-config)
  coi_user_data = templatefile("${path.module}/templates/cloud-config.yml.tftpl", {
    user       = "yc-user"
    public_key = local.public_key
  })
}

# Сервер TeamCity: контейнер jetbrains/teamcity-server, веб-интерфейс на порту 8111.
# Прерываемая: данные сервера живут внутри контейнера и пропадут при остановке ВМ -
# проходим TeamCity-часть за один подход (после шага 8 конфигурация есть в репозитории).
resource "yandex_compute_instance" "teamcity_server" {
  name        = "teamcity-server"
  hostname    = "teamcity-server"
  platform_id = "standard-v3"

  resources {
    cores         = 4
    memory        = 4
    core_fraction = 50
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.coi.id
      type     = "network-hdd"
      size     = 30
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.cicd.id]
  }

  metadata = {
    docker-container-declaration = file("${path.module}/templates/teamcity-server.yml")
    user-data                    = local.coi_user_data
  }
}

# Агент TeamCity: контейнер jetbrains/teamcity-agent, SERVER_URL - внутренний адрес сервера
# (не меняется при перезапуске ВМ, в отличие от публичного)
resource "yandex_compute_instance" "teamcity_agent" {
  name        = "teamcity-agent"
  hostname    = "teamcity-agent"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 50
  }

  scheduling_policy {
    preemptible = true
  }

  # SSD: квота на HDD в зоне (50 ГиБ) уже занята дисками сервера (30) и Nexus (20);
  # 20 ГБ хватает (минимум для образа - 15 ГБ)
  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.coi.id
      type     = "network-ssd"
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.cicd.id]
  }

  metadata = {
    docker-container-declaration = templatefile("${path.module}/templates/teamcity-agent.yml.tftpl", {
      server_url = "http://${yandex_compute_instance.teamcity_server.network_interface[0].ip_address}:8111"
    })
    user-data = local.coi_user_data
  }
}

# Nexus: CentOS 7, настраивается плейбуком ../infrastructure/site.yml
resource "yandex_compute_instance" "nexus" {
  name        = "nexus-01"
  hostname    = "nexus-01"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.centos.id
      type     = "network-hdd"
      size     = 20
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.cicd.id]
  }

  metadata = {
    ssh-keys = "centos:${local.public_key}"
  }
}
