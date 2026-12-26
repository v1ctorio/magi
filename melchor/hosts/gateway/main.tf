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

variable "private_bridge" {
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

  bios       = "seabios"
  boot_order = ["virtio0", "ide3"]

  disk {
    datastore_id = var.datastore_id
    interface    = "virtio0"
    import_from  = "local:import/gateway.qcow2"
    size         = 16
    discard      = "on"
    backup       = true
  }

  # Keep the existing rescue drive empty.
  cdrom {
    interface = "ide3"
    file_id   = "none"
  }

  agent {
    enabled = true
  }

  # net0: LAN
  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  # net1: private services
  network_device {
    bridge = var.private_bridge
    model  = "virtio"
  }

  lifecycle {
    prevent_destroy = true
    # Seed new disks only. Update running guests with nixos-rebuild.
    ignore_changes = [disk[0].import_from]
  }
}
