resource "proxmox_vm_qemu" "fedora_node" {

  count     = 4
  name      = "fedora-node-${count.index + 1}"
  ipconfig0 = "ip=192.168.1.${51 + count.index}/24,gw=192.168.1.1"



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
      #host    = "192.168.1.${51 + count.index}"
    }

    inline = [
      "sudo hostnamectl set-hostname fedora-node-${count.index + 1}",
      
      "sudo dnf install -y cloud-init cloud-utils-growpart",
      
      # Enable and start the service
      "sudo systemctl enable --now cloud-init",
      
      # IMPORTANT: Clean the machine-id so it generates a new one on reboot
      "sudo rm -f /etc/machine-id",
      "sudo systemd-machine-id-setup",
      
      # Mark cloud-init to run on next boot
      "sudo touch /etc/cloud/cloud-init.disabled",
      "sudo rm /etc/cloud/cloud-init.disabled",
      
      "echo 'Proxmox migration successful' > /home/admin/success.txt"
    ]
  }
}
