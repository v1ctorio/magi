terraform {
  required_version = ">= 1.10"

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

resource "proxmox_network_linux_bridge" "private" {
  node_name = "melchor"
  name      = "vmbr1"
  address   = "10.69.4.2/24"

  lifecycle {
    prevent_destroy = true
  }
}

module "gateway" {
  source         = "./hosts/gateway"
  private_bridge = proxmox_network_linux_bridge.private.name
}

module "core" {
  source         = "./hosts/core"
  private_bridge = proxmox_network_linux_bridge.private.name
}

module "media" {
  source         = "./hosts/media"
  private_bridge = proxmox_network_linux_bridge.private.name
}

module "play" {
  source         = "./hosts/play"
  private_bridge = proxmox_network_linux_bridge.private.name
  debian_image   = module.media.debian_image
}
