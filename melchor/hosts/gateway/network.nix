{
  networking = {
    nftables.tables.gateway = {
      family = "ip";
      content = ''
        chain postrouting {
          type nat hook postrouting priority srcnat; policy accept;
          oifname "uplink" ip saddr 10.69.4.0/24 ip daddr != 192.168.68.0/24 masquerade
        }
      '';
    };
    firewall = {
      filterForward = true;
      extraForwardRules = ''
        # Private guests can reach the internet, but cannot initiate LAN connections.
        iifname "private" oifname "uplink" ip saddr 10.69.4.0/24 ip daddr != 192.168.68.0/24 accept
        # M clients can reach every private guest via the Deco static route.
        iifname "uplink" oifname "private" ip saddr 192.168.68.0/24 accept
      '';
    };
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = 1;
  systemd.network = {
    # Proxmox i440fx assigns net0 to PCI slot 0x12 and net1 to 0x13.
    links."10-uplink" = {
      matchConfig.Path = "pci-0000:00:12.0";
      linkConfig.Name = "uplink";
    };
    links."10-private" = {
      matchConfig.Path = "pci-0000:00:13.0";
      linkConfig.Name = "private";
    };
    networks."20-uplink" = {
      matchConfig.Name = "uplink";
      address = [ "192.168.68.20/24" ];
      routes = [ { Gateway = "192.168.68.1"; } ];
    };
    networks."20-private" = {
      matchConfig.Name = "private";
      address = [ "10.69.4.1/24" ];
    };
  };
}
