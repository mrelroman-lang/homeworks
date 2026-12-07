#output "public_vm_ip" {
#  description = "Публичный IP виртуальной машины в публичной подсети"
#  value       = yandex_compute_instance.public_vm.network_interface.0.nat_ip_address
#}
#
#output "private_vm_internal_ip" {
#  description = "Внутренний IP виртуальной машины в приватной подсети"
#  value       = yandex_compute_instance.private_vm.network_interface.0.ip_address
#}
#
#output "nat_instance_internal_ip" {
#  description = "Внутренний IP NAT-инстанса"
#  value       = yandex_compute_instance.nat.network_interface.0.ip_address
#}

output "bucket_image_url" {
  value = "https://${yandex_storage_object.image.bucket}.storage.yandexcloud.net/${yandex_storage_object.image.key}"
}

output "nlb_public_ip" {
  value = one(yandex_lb_network_load_balancer.nlb.listener[*].external_address_spec[*].address)
}

output "target_group_id" {
  value = one(yandex_compute_instance_group.lamp.load_balancer[*].target_group_id)
}

