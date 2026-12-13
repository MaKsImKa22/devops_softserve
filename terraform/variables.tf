variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  default     = "tf-ubuntu"
}

variable "vcpu" {
  type    = number
  default = 2
}

variable "memory_mb" {
  type    = number
  default = 1024
}

variable "disk_size_gb" {
  type    = number
  default = 10
}

variable "image_url" {
  description = "Ubuntu cloud image used as the base disk"
  type        = string
  default     = "https://cloud-images.ubuntu.com/minimal/releases/noble/release/ubuntu-24.04-minimal-cloudimg-amd64.img"
}

variable "ssh_public_key_path" {
  description = "Public key that will be allowed to log in as user 'ubuntu'"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "domain_type" {
  description = "kvm when hardware virtualization is available, otherwise qemu (software emulation)"
  type        = string
  default     = "qemu"
}
