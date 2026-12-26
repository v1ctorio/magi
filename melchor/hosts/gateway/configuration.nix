{
  imports = [
    ./disks.nix
    ./network.nix
  ];

  networking.hostName = "gateway";

  services.vnstat.enable = true;
  services.beszel.agent.environment.NICS = "uplink,private";

  environment.persistence."/persist".directories = [ "/var/lib/nixos" "/var/lib/vnstat" ];
}
