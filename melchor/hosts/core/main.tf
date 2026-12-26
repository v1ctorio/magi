terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
  }
}

variable "private_bridge" {
  type = string
}

resource "proxmox_virtual_environment_vm" "core" {
  name       = "core"
  node_name  = "melchor"
  vm_id      = 101
  protection = true
  boot_order = ["virtio0", "ide3"]

  startup {
    order = 2
  }

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 8192
    floating  = 8192 # Lets Proxmox see real usage.
  }

  operating_system {
    type = "l26"
  }

  agent {
    enabled = true
  }

  network_device {
    bridge = var.private_bridge
  }

  disk {
    interface    = "virtio0"
    datastore_id = "local-zfs"
    size         = 40
    discard      = "on"
  }

  # Installer. Boots only while the system disk is blank.
  cdrom {
    interface = "ide3"
    file_id   = "local:iso/nixos-minimal.iso"
  }

  # Application data
  disk {
    interface    = "virtio1"
    datastore_id = "local-zfs"
    size         = 100
    discard      = "on"
  }

  lifecycle {
    prevent_destroy = true
  }
}
