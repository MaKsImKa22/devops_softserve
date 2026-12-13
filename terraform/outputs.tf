output "vm_name" {
  value = libvirt_domain.vm.name
}

output "vm_ip" {
  value = try(libvirt_domain.vm.network_interface[0].addresses[0], "")
}

output "ssh" {
  value = "ssh ubuntu@${try(libvirt_domain.vm.network_interface[0].addresses[0], "<ip>")}"
}
