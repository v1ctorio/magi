{ pkgs, ... }:
{
  imports = [ ./network.nix ];

  networking.hostName = "gateway";

  # Relay LAN discovery only. Clients stream directly from Media.
  systemd.services.jellyfin-discovery = {
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    serviceConfig = {
      DynamicUser = true;
      TasksMax = 32;
      Restart = "on-failure";
      ExecStart = "${pkgs.socat}/bin/socat -T2 UDP4-RECVFROM:7359,so-bindtodevice=uplink,range=192.168.68.0/24,fork UDP4:10.69.4.20:7359";
    };
  };

  disko.devices.disk.system.content.partitions.persist = {
    size = "1G";
    content = { type = "filesystem"; format = "ext4"; mountpoint = "/persist"; };
  };
  environment.persistence."/persist".directories = [
    "/var/lib/nixos"
    "/var/lib/vnstat"
    { directory = "/var/lib/private"; mode = "0700"; } # AdGuard Home
  ];

  # Home DNS. The login password is in secrets/adguard.age.
  services.adguardhome = {
    enable = true;
    settings = {
      users = [ { name = "vic"; password = "$2y$05$l66.zKnl7o5/B5KPAidpQ.e2aT9i8v1pOI0jFwFK9Hwflk55UcKMm"; } ];
      dns.bind_hosts = [ "192.168.68.20" "10.69.4.1" ];
      dns.ratelimit = 0;
      querylog.interval = "168h";
      filtering.rewrites_enabled = true;
      filtering.rewrites = map (r: r // { enabled = true; }) [
        { domain = "*.m.env.lu"; answer = "10.69.4.10"; }
        { domain = "gateway.m.env.lu"; answer = "10.69.4.1"; }
        { domain = "melchor.m.env.lu"; answer = "10.69.4.2"; }
      ];
    };
  };

  services.vnstat.enable = true;
  services.beszel.agent.environment.NICS = "uplink,private";
}
