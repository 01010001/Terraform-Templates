resource "proxmox_vm_qemu" "fedora_node" {
  name        = var.vm_name
  target_node = "ProxmoxVM"
  clone       = "fedora-39-template"
  agent       = 1
  os_type     = "cloud-init"
  memory      = 2048
  scsihw      = "virtio-scsi-single"
  bootdisk    = "scsi0"

  disk {
    iothread = true
    slot     = "scsi0"
    size     = "15G"
    storage  = "local-lvm"
  }

  cpu {
    cores  = 1
    vcores = 0
  }

  network {
    id     = 0
    model  = "virtio"
    bridge = "vmbr0"
  }

  lifecycle {
    ignore_changes = [
      network,
    ]
  }

  # Wait for IP to be available via QEMU agent
  # The provider uses the IP reported by the agent for connection

  provisioner "remote-exec" {
    connection {
      type     = "ssh"
      user     = "admin"
      password = "password123"
      host     = self.default_ipv4_address
    }

    inline = [
      "sudo hostnamectl set-hostname ${var.vm_name}",
      "echo 'Proxmox migration successful' > /home/admin/success.txt"
    ]
  }
}
