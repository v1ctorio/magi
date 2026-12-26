# Adopt Melchor's existing private bridge
import {
  to = proxmox_network_linux_bridge.private
  id = "melchor:vmbr1"
}

resource "proxmox_network_linux_bridge" "private" {
  node_name = "melchor"
  name      = "vmbr1"
  address   = "10.69.4.2/24"
  autostart = true

  lifecycle {
    prevent_destroy = true
  }
}
