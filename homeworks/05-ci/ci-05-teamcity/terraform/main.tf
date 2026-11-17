resource "yandex_vpc_network" "develop" {
  name = var.vpc_name
}
resource "yandex_vpc_subnet" "develop" {
  name           = var.vpc_name
  zone           = var.default_zone
  network_id     = yandex_vpc_network.develop.id
  v4_cidr_blocks = var.default_cidr
}

# ВМ TeamCity: образ с Docker, контейнер описывается в метаданных (docker-container-declaration)
data "yandex_compute_image" "coi" {
  family = "container-optimized-image"
}

# ВМ Nexus: плейбук из задания рассчитан на CentOS 7 (yum, java-1.8.0-openjdk)
data "yandex_compute_image" "centos" {
  family = "centos-7"
}
