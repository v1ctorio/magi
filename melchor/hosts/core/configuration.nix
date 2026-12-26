{
  networking.hostName = "core";
  systemd.network.networks."10-private" = {
    matchConfig.Path = "pci-0000:00:12.0";
    address = [ "10.69.4.10/24" ];
    routes = [ { Gateway = "10.69.4.1"; } ];
  };

  disko.devices.disk.system.imageSize = "40G";
  # Application data lives on its own disk, formatted on first boot.
  fileSystems."/persist" = {
    device = "/dev/vdb";
    fsType = "ext4";
    autoFormat = true;
  };
  environment.persistence."/persist".directories = [ "/var/lib" "/srv" ];

  virtualisation.docker.enable = true;
  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
  };
}
