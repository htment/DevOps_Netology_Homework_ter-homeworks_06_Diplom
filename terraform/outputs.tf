output "vm_ip" {
  value = yandex_compute_instance.vm.network_interface[0].nat_ip_address
}

output "registry_id" {
  value = yandex_container_registry.registry.id
}

output "db_host" {
  value = yandex_mdb_mysql_cluster.db.host[0].fqdn
}

output "connect" {
  value = "ssh ubuntu@${yandex_compute_instance.vm.network_interface[0].nat_ip_address}"
}