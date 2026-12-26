{
  imports = [ ./network.nix ];

  networking.hostName = "gateway";

  disko.devices.disk.system.content.partitions.persist = {
    size = "1G";
    content = { type = "filesystem"; format = "ext4"; mountpoint = "/persist"; };
  };
  environment.persistence."/persist".directories = [ "/var/lib/nixos" "/var/lib/vnstat" ];

  services.vnstat.enable = true;
  services.beszel.agent.environment.NICS = "uplink,private";
}
