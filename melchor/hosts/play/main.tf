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

variable "debian_image" {
  type = string
}

resource "proxmox_virtual_environment_vm" "play" {
  name       = "play"
  node_name  = "melchor"
  vm_id      = 103
  protection = true
  boot_order = ["virtio0"]

  startup {
    order = 4
  }

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 6144
  }

  operating_system {
    type = "l26"
  }

  agent {
    enabled = true
    timeout = "30s"
  }

  serial_device {}

  network_device {
    bridge = var.private_bridge
  }

  # Cloud-init configures networking and SSH on first boot.
  initialization {
    datastore_id = "local-zfs"

    dns {
      servers = ["1.1.1.1", "9.9.9.9"]
    }

    ip_config {
      ipv4 {
        address = "10.69.4.30/24"
        gateway = "10.69.4.1"
      }
    }

    user_account {
      username = "vic"
      keys     = regexall("ssh-ed25519 [A-Za-z0-9+/=]+", file("${path.root}/../identity.nix"))
    }
  }

  # Debian, vault, app data and agent homes. Proxmox snapshots replace NixOS rollbacks.
  disk {
    interface    = "virtio0"
    datastore_id = "local-zfs"
    import_from  = var.debian_image
    size         = 140
    discard      = "on"
  }

  lifecycle {
    prevent_destroy = true
  }
}
