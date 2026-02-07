packer {
  required_plugins {
    virtualbox = {
      version = "~> 1"
      source  = "github.com/hashicorp/virtualbox"
    }
    vagrant = {
      version = "~> 1"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

source "virtualbox-iso" "fedora" {
  guest_os_type        = "Fedora_64"
  iso_url              = "https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-dvd-x86_64-39-1.5.iso" 
  iso_checksum         = "file:https://archive.fedoraproject.org/pub/archive/fedora/linux/releases/39/Server/x86_64/iso/Fedora-Server-39-1.5-x86_64-CHECKSUM"
  ssh_username         = "admin"
  ssh_password         = "password123"
  ssh_timeout          = "20m"
  http_directory       = "http"
  
  disk_size            = 15360
  headless             = false
  output_directory     = "F:/virtualbox-builds2/fedora"

  boot_wait    = "5s"
  boot_command = [
    "<up>e<down><down><end>",
    " inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg inst.text nomodeset<enter>",
    "<leftCtrlOn>x<leftCtrlOff>"
  ]
  shutdown_command     = "echo 'password123' | sudo -S /sbin/halt -h -p"
  guest_additions_mode = "upload"
  # REMOVED: format = "ova"  # This was forcing OVA output

  vboxmanage = [
    ["modifyvm", "{{.Name}}", "--memory", "2048"],
    ["modifyvm", "{{.Name}}", "--cpus", "1"]
  ]
}

build {
  sources = ["source.virtualbox-iso.fedora"]

  provisioner "shell" {
    inline = [
      "sudo dnf update -y",
      "sudo dnf install -y virtualbox-guest-additions",
      # Enable and start the guest additions service
      "sudo systemctl enable vboxservice",
      "sudo systemctl start vboxservice || true",
      "sudo dnf clean all",
      "sudo rm -rf /var/cache/dnf"
    ]
  }

  # ADD THIS: Convert to Vagrant .box format
  post-processor "vagrant" {
    output               = "F:/virtualbox-builds/fedora-{{timestamp}}.box"
    compression_level    = 6
    keep_input_artifact  = false  # Remove intermediate files to save space
  }
}