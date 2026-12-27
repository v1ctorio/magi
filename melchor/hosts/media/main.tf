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

resource "proxmox_download_file" "debian" {
  node_name          = "melchor"
  datastore_id       = "local"
  content_type       = "import"
  url                = "https://cloud.debian.org/images/cloud/trixie/20261217-2695/debian-13-generic-amd64-20261217-2695.qcow2"
  checksum_algorithm = "sha512"
  checksum           = "9f1a8c1fbca490070086a4c815400a9e6da6815aabe14cc855f295177feb51b4d24eb88beeafcd8979231f7b0571b03cea264aa4a1c4eb8e18fcbcf8fb953c96"
}

resource "proxmox_virtual_environment_vm" "media" {
  name       = "media"
  node_name  = "melchor"
  vm_id      = 102
  protection = true
  boot_order = ["virtio0"]

  startup {
    order = 3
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
        address = "10.69.4.20/24"
        gateway = "10.69.4.1"
      }
    }

    user_account {
      username = "vic"
      keys     = regexall("ssh-ed25519 [A-Za-z0-9+/=]+", file("${path.root}/../identity.nix"))
    }
  }

  # Debian system disk
  disk {
    interface    = "virtio0"
    datastore_id = "local-zfs"
    import_from  = proxmox_download_file.debian.id
    size         = 64
    discard      = "on"
  }

  # Application state at /srv/appdata
  disk {
    interface    = "virtio1"
    datastore_id = "local-zfs"
    serial       = "media-appdata"
    size         = 32
    discard      = "on"
  }

  # Downloads and libraries share /srv/data for hardlinks
  disk {
    interface    = "virtio2"
    datastore_id = "local-zfs"
    serial       = "media-library"
    size         = 300
    discard      = "on"
    backup       = false
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "debian_image" {
  value = proxmox_download_file.debian.id
}
