# Terraform (завдання 6): віртуальна машина

Terraform створює VM `tf-ubuntu` (Ubuntu 24.04 minimal cloud image) через libvirt/QEMU
всередині нашої DevOps-VM:

- пул дисків `terraform` (`/var/lib/libvirt/terraform`);
- базовий образ Ubuntu + диск VM 10 GB поверх нього (copy-on-write);
- cloud-init: hostname, користувач `ubuntu` з SSH-ключем, `/etc/motd`;
- домен 2 vCPU / 1 GB RAM у мережі libvirt `default` (NAT, 192.168.122.0/24).

KVM у VM недоступний (VirtualBox працює поверх Hyper-V), тому `domain_type = "qemu"`
(програмна емуляція). На машині з KVM: `-var domain_type=kvm`.

## Підготовка (один раз)

```bash
sudo apt-get install -y terraform qemu-system-x86 qemu-utils libvirt-daemon-system libvirt-clients genisoimage
sudo usermod -aG libvirt,kvm $USER
echo 'security_driver = "none"' | sudo tee -a /etc/libvirt/qemu.conf && sudo systemctl restart libvirtd
```

## Використання

```bash
cd terraform
terraform init
terraform plan
terraform apply          # ~2-5 хв
ssh ubuntu@$(terraform output -raw vm_ip)
terraform destroy        # видалити VM
```

Результат у нас: `Apply complete! Resources: 5 added`, VM `tf-ubuntu` = 192.168.122.213,
по SSH відповідає, cloud-init `status: done`.
