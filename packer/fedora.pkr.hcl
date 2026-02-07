packer {
  required_plugins {
    virtualbox = {
      version = "~> 1"
      source  = "github.com/hashicorp/virtualbox"
    }
  }
}

source "virtualbox-iso" "fedora" {
  guest_os_type        = "Fedora_64"  # Changed from RedHat_64
  iso_url              = "https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-dvd-x86_64-39-1.5.iso" 
  iso_checksum         = "file:https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-39-1.5-x86_64-CHECKSUM"
  ssh_username         = "admin"
  ssh_password         = "password123"
  ssh_timeout          = "20m"
  http_directory       = "http"
  
  # Fedora often requires 'inst.ks' instead of just 'ks'
  boot_command = [
    "<tab> inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg<enter><wait>"
  ]
  
  shutdown_command     = "echo 'password123' | sudo -S /sbin/halt -h -p"
  format               = "ova"
  output_directory     = "../builds"
  guest_additions_mode = "upload" # Uploads the ISO to the guest
}


build {
  sources = ["source.virtualbox-iso.fedora"]

  provisioner "shell" {
    inline = [
      # Install dependencies for Guest Additions
      "sudo dnf install -y kernel-devel kernel-headers make gcc perl bzip2 elfutils-libelf-devel",
      
      # Mount and install the Guest Additions
      "sudo mount -o loop /home/admin/VBoxGuestAdditions.iso /mnt",
      "sudo /mnt/VBoxLinuxAdditions.run --nox11",
      "sudo umount /mnt",
      "rm /home/admin/VBoxGuestAdditions.iso",
      
      # Cleanup and update
      "sudo dnf clean all",
      "sudo dnf update -y"
    ]
  }
}