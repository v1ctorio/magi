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
  boot_order = ["virtio0"]

  startup {
    order = 2
  }

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 8192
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
    import_from  = "local:import/core.qcow2"
    size         = 40
    discard      = "on"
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
    # Seed new disks only. Update running guests with nixos-rebuild.
    ignore_changes = [disk[0].import_from]
  }
}
