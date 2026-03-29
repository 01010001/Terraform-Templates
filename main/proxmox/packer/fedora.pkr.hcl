packer {
  required_plugins {
    proxmox = {
      version = "~> 1"
      source  = "github.com/hashicorp/proxmox"
    }
  }
}

variable "proxmox_url" {
  type    = string
  default = "https://192.168.1.34:8006/api2/json"
}

variable "proxmox_username" {
  type    = string
  default = "root@pam"
}

variable "proxmox_password" {
  type    = string
  default = "b450ms2h"
}

variable "proxmox_node" {
  type    = string
  default = "ProxmoxVM"
}

source "proxmox-iso" "fedora" {
  proxmox_url = var.proxmox_url
  username    = var.proxmox_username
  password    = var.proxmox_password
  node        = var.proxmox_node
  insecure_skip_tls_verify = true

  iso_url          = "https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-dvd-x86_64-39-1.5.iso"
  iso_checksum     = "file:https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-39-1.5-x86_64-CHECKSUM"
  iso_storage_pool = "local"
  
  vm_name          = "fedora-39-template"
  vm_id            = 9000
  template_description = "Fedora 39 Template built with Packer"

  qemu_agent      = true
  cores           = 2
  memory          = 2048
  scsi_controller = "virtio-scsi-pci"

  disks {
    disk_size    = "15G"
    storage_pool = "local-lvm"
    type         = "scsi"
  }

  network_adapters {
    model  = "virtio"
    bridge = "vmbr0"
    firewall = "false"
  }

  ssh_username         = "admin"
  ssh_password         = "password123"
  ssh_timeout          = "20m"
  
  http_directory       = "http"
  http_bind_address    = "192.168.1.14"
  http_port_min        = 8000
  http_port_max        = 8100

  boot_wait    = "10s"
  boot_command = [
    "<up>e<down><down><end>",
    " inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg ip=dhcp inst.text nomodeset<enter>",
    "<leftCtrlOn>x<leftCtrlOff>"
  ]
}

build {
  sources = ["source.proxmox-iso.fedora"]

  provisioner "shell" {
    inline = [
      "sudo dnf update -y",
      
      "sudo dnf clean all",
      "sudo rm -rf /var/cache/dnf"
    ]
  }
}