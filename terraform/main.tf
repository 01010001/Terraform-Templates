resource "proxmox_vm_qemu" "fedora_node" {
  name        = var.vm_name
  target_node = "pve"
  clone       = "fedora-39-template"
  agent       = 1
  os_type     = "cloud-init"
  cores       = 2
  sockets     = 1
  cpu         = "host"
  memory      = 2048
  scsi_hardware = "virtio-scsi-pci"
  bootdisk    = "scsi0"

  disk {
    slot = 0
    size = "15G"
    type = "scsi"
    storage = "local-lvm"
  }

  network {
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
