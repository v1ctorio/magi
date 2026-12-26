{
  networking = {
    useDHCP = false;
    useNetworkd = true;
    enableIPv6 = false;
    nameservers = [ "1.1.1.1" "9.9.9.9" ];
    nftables = {
      enable = true;
      tables.gateway = {
        family = "ip";
        content = ''
          chain postrouting {
            type nat hook postrouting priority srcnat; policy accept;
            oifname "uplink" ip saddr 10.69.4.0/24 ip daddr != 192.168.68.0/24 masquerade
          }
        '';
      };
    };
    firewall = {
      filterForward = true;
      extraInputRules = ''
        iifname "uplink" ip saddr 192.168.68.0/24 tcp dport 22 accept
        iifname "private" ip saddr 10.69.4.2 tcp dport 22 accept
      '';
      extraForwardRules = ''
        # Private guests can reach the internet, but cannot initiate LAN connections.
        iifname "private" oifname "uplink" ip saddr 10.69.4.0/24 ip daddr != 192.168.68.0/24 accept
        # Madrid clients can reach Core's web proxy via the Deco static route.
        iifname "uplink" oifname "private" ip saddr 192.168.68.0/24 ip daddr 10.69.4.10 tcp dport { 80, 443 } accept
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
