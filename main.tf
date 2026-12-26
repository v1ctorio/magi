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

variable "nixos-minimal" {
  description = "Shared NixOS minimal installer volume on Proxmox."
  type        = string
  default     = "local:iso/nixos-minimal.iso"
  nullable    = false
}

variable "gateway_iso" {
  description = "Override the shared installer for Gateway, or set to none to eject."
  type        = string
  default     = null
}

module "gateway" {
  source = "./hosts/gateway"

  node_name    = "melchor"
  datastore_id = "local-zfs"
  installer    = coalesce(var.gateway_iso, var.nixos-minimal)
}
