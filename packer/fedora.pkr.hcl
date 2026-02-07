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
  
  # --- DISK OPTIMIZATION START ---
  disk_size            = 15360  # 10 GB (Minimum viable size)
  headless             = false  # Keep false to see errors, set true later
  # --- DISK OPTIMIZATION END ---

  # --- LOCATION CHANGE START ---
  output_directory     = "F:/virtualbox-builds/fedora" # Moves build artifacts to F:
  # --- LOCATION CHANGE END ---

  boot_wait    = "5s"
  boot_command = [
    "<up>e<down><down><end>",
    " inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg inst.text nomodeset<enter>",
    "<leftCtrlOn>x<leftCtrlOff>"
  ]
  shutdown_command     = "echo 'password123' | sudo -S /sbin/halt -h -p"
  guest_additions_mode = "upload"
  format               = "ova"

  vboxmanage = [
    ["modifyvm", "{{.Name}}", "--memory", "2048"],
    ["modifyvm", "{{.Name}}", "--cpus", "1"]
  ]
}

build {
  sources = ["source.virtualbox-iso.fedora"]

  # SIMPLIFIED PROVISIONER (Native Fedora Packages)
  provisioner "shell" {
    inline = [
      "sudo dnf update -y",
      # Install the Guest Additions from Fedora's official repo
      "sudo dnf install -y virtualbox-guest-additions",
      "sudo dnf clean all",
      "sudo rm -rf /var/cache/dnf"
    ]
  }
}