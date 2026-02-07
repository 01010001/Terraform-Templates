resource "virtualbox_vm" "fedora_node" {
  name   = "fedora-server"
  image  = "../builds/fedora.ova"
  cpus   = 2
  memory = "2048 mib"

  network_adapter {
    type           = "nat"
    host_interface = "vboxnet0"
  }

  provisioner "remote-exec" {
    connection {
      type     = "ssh"
      user     = "admin"
      password = "password123"
      # This attribute relies on Guest Additions being active
      host     = self.network_adapter[0].ipv4_address 
    }

    inline = [
      "sudo hostnamectl set-hostname fedora-prod-01",
      "echo 'Guest additions are working' > /home/admin/verify.txt"
    ]
  }
}