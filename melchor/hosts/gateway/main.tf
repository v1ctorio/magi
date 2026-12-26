terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

variable "node_name" {
  type = string
}

variable "datastore_id" {
  type = string
}

variable "installer" {
  type = string
}

resource "proxmox_virtual_environment_vm" "gateway" {
  name      = "gateway"
  node_name = var.node_name
  vm_id     = 100

  protection = true
  on_boot    = true
  startup {
    order = 1
  }

  cpu {
    cores = 2
    type  = "host"
  }

  memory {
    dedicated = 2048
  }

  operating_system {
    type = "l26"
  }

  # Match GRUB's /dev/vda in hosts/common.nix. Fall back to the ISO on a blank disk.
  bios       = "seabios"
  boot_order = ["virtio0", "ide3"]

  disk {
    datastore_id = var.datastore_id
    interface    = "virtio0"
    size         = 16
    discard      = "on"
    backup       = true
  }

  cdrom {
    interface = "ide3"
    file_id   = var.installer
  }

  agent {
    enabled = var.installer == "none"
  }

  # net0: LAN
  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # net1: private services
  network_device {
    bridge = "vmbr1"
    model  = "virtio"
  }

  lifecycle {
    prevent_destroy = true
  }
}
