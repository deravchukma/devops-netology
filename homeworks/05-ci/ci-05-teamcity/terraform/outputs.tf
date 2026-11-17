output "teamcity_url" {
  description = "Веб-интерфейс TeamCity"
  value       = "http://${yandex_compute_instance.teamcity_server.network_interface[0].nat_ip_address}:8111"
}

output "nexus_url" {
  description = "Веб-интерфейс Nexus"
  value       = "http://${yandex_compute_instance.nexus.network_interface[0].nat_ip_address}:8081"
}

output "nexus_internal_url" {
  description = "Адрес Nexus для pom.xml: агент TeamCity ходит в Nexus по внутренней сети"
  value       = "http://${yandex_compute_instance.nexus.network_interface[0].ip_address}:8081"
}

output "vms" {
  description = "Адреса ВМ стенда"
  value = {
    for vm in [yandex_compute_instance.teamcity_server, yandex_compute_instance.teamcity_agent, yandex_compute_instance.nexus] :
    vm.name => {
      external_ip = vm.network_interface[0].nat_ip_address
      internal_ip = vm.network_interface[0].ip_address
    }
  }
}
