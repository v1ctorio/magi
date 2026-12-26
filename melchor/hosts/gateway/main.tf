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

resource "proxmox_virtual_environment_vm" "gateway" {
  name       = "gateway"
  node_name  = "melchor"
  vm_id      = 100
  protection = true
  boot_order = ["virtio0", "ide3"]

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

  agent {
    enabled = true
  }

  # net0: LAN
  network_device {
    bridge = "vmbr0"
  }

  # net1: private services
  network_device {
    bridge = var.private_bridge
  }

  disk {
    interface    = "virtio0"
    datastore_id = "local-zfs"
    import_from  = "local:import/gateway.qcow2"
    size         = 16
    discard      = "on"
  }

  # Keep the existing rescue drive empty.
  cdrom {
    interface = "ide3"
    file_id   = "none"
  }

  lifecycle {
    prevent_destroy = true
    # Seed new disks only. Update running guests with nixos-rebuild.
    ignore_changes = [disk[0].import_from]
  }
}
