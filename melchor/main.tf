terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "0.127.0"
    }
  }
}

# Set PROXMOX_VE_API_TOKEN in the environment.
provider "proxmox" {
  endpoint = "https://melchor.m.env.lu:8006/"
  insecure = true
}

module "gateway" {
  source = "./hosts/gateway"

  node_name      = "melchor"
  datastore_id   = "local-zfs"
  private_bridge = proxmox_network_linux_bridge.private.name
}
