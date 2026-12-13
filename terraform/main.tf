# Task 6: create a virtual machine with Terraform (libvirt/QEMU).

resource "libvirt_pool" "tf" {
  name = "terraform"
  type = "dir"
  target {
    path = "/var/lib/libvirt/terraform"
  }
}

resource "libvirt_volume" "base" {
  name   = "ubuntu-24.04-base.qcow2"
  pool   = libvirt_pool.tf.name
  source = var.image_url
  format = "qcow2"
}

resource "libvirt_volume" "disk" {
  name           = "${var.vm_name}.qcow2"
  pool           = libvirt_pool.tf.name
  base_volume_id = libvirt_volume.base.id
  size           = var.disk_size_gb * 1024 * 1024 * 1024
}

resource "libvirt_cloudinit_disk" "init" {
  name = "${var.vm_name}-init.iso"
  pool = libvirt_pool.tf.name
  user_data = templatefile("${path.module}/cloud-init.yaml", {
    hostname = var.vm_name
    ssh_key  = trimspace(file(pathexpand(var.ssh_public_key_path)))
  })
}

resource "libvirt_domain" "vm" {
  name   = var.vm_name
  type   = var.domain_type
  vcpu   = var.vcpu
  memory = var.memory_mb

  cloudinit = libvirt_cloudinit_disk.init.id

  disk {
    volume_id = libvirt_volume.disk.id
  }

  network_interface {
    network_name   = "default"
    wait_for_lease = true
  }

  console {
    type        = "pty"
    target_type = "serial"
    target_port = "0"
  }
}
