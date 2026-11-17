resource "yandex_vpc_security_group" "cicd" {
  name       = "cicd"
  network_id = yandex_vpc_network.develop.id
  folder_id  = var.folder_id

  ingress {
    protocol       = "TCP"
    description    = "ssh"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }
  ingress {
    protocol       = "TCP"
    description    = "веб-интерфейс TeamCity"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 8111
  }
  ingress {
    protocol       = "TCP"
    description    = "веб-интерфейс и репозитории Nexus"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 8081
  }
  ingress {
    protocol       = "ANY"
    description    = "трафик между ВМ стенда (агент -> сервер, агент -> Nexus)"
    v4_cidr_blocks = var.default_cidr
    from_port      = 0
    to_port        = 65535
  }

  egress {
    protocol       = "ANY"
    description    = "весь исходящий трафик"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}
