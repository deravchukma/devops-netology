resource "local_file" "inventory" {
  content = templatefile("${path.module}/templates/hosts.yml.tftpl", {
    nexus_ip = yandex_compute_instance.nexus.network_interface[0].nat_ip_address
  })

  filename        = "${abspath(path.module)}/../infrastructure/inventory/cicd/hosts.yml"
  file_permission = "0644"
}
