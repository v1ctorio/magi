{
  imports = [ ./services.nix ];

  networking.hostName = "core";
  systemd.network.networks."10-private" = {
    matchConfig.Path = "pci-0000:00:12.0";
    address = [ "10.69.4.10/24" ];
    routes = [ { Gateway = "10.69.4.1"; } ];
  };

  # Application data lives on its own disk, formatted on first boot.
  fileSystems."/persist" = {
    device = "/dev/vdb";
    fsType = "ext4";
    autoFormat = true;
  };
  environment.persistence."/persist".directories = [ "/var/lib" "/srv" ];

  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
  };
  # Systems missing from this list are deleted from the Hub, history included.
  systemd.services.beszel-hub.preStart = let
    config = builtins.toFile "beszel.yml" (builtins.toJSON {
      systems = [
        { name = "core"; host = "core.m.env.lu"; }
        { name = "gateway"; host = "gateway.m.env.lu"; }
        { name = "media"; host = "media.m.env.lu"; }
        { name = "play"; host = "play.m.env.lu"; }
      ];
    });
  in "mkdir -p beszel_data && ln -sf ${config} beszel_data/config.yml";
}
