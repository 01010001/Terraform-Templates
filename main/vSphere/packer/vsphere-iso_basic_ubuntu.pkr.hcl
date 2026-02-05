# Copyright (c) HashiCorp, Inc.
# SPDX-License-Identifier: MPL-2.0

packer {
  required_plugins {
    vsphere = {
      version = ">= 2.0.0"
      source  = "github.com/hashicorp/vsphere"
    }
  }
}

source "vsphere-iso" "this" {
  vcenter_server      = var.vsphere_server
  username            = var.vsphere_user
  password            = var.vsphere_password
  datacenter          = var.datacenter
  host                = var.host
  #folder              = var.folder
  insecure_connection = true

  resource_pool = ""

  vm_name       = "rheltemplatefromterraform"
  guest_os_type = "rhel9_64Guest"

  CPUs            = 2
  RAM             = 2048
  RAM_reserve_all = true

  ssh_username = "datatem"
  ssh_password = "datatem"
  ssh_timeout  = "30m"

  /* Uncomment when running on vcsim
  ssh_host     = "127.0.0.1"
  ssh_port     = 2222

  configuration_parameters = {
    "RUN.container" : "lscr.io/linuxserver/openssh-server:latest"
    "RUN.mountdmi" : "false"
    "RUN.port.2222" : "2222"
    "RUN.env.USER_NAME" : "ubuntu"
    "RUN.env.USER_PASSWORD" : "ubuntu"
    "RUN.env.PASSWORD_ACCESS" : "true"
  }
  */

  disk_controller_type = ["pvscsi"]
  datastore            = var.datastore
  storage {
    disk_size             = 16384
    disk_thin_provisioned = true
  }

  iso_paths = ["[datastore1] ISOS/rhel-9.4-x86_64-dvd.iso"]

  network_adapters {
    network = var.network_name
  }

  cd_files = ["./ks.cfg"]
  cd_label = "OEMDRV"
  
  boot_command = ["<up><wait><tab> inst.ks=hd:/dev/sr1:/ks.cfg<enter>"]

}

build {
  sources = [
    "source.vsphere-iso.this"
  ]

  provisioner "shell-local" {
    inline = ["echo the address is: $PACKER_HTTP_ADDR and build name is: $PACKER_BUILD_NAME"]
  }
}
