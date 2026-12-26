# Beszel agent for every guest. The Hub on Core connects to port 45876.
let
  hubKey = "/persist/beszel-hub.pub";
in
{
  services.beszel.agent = {
    enable = true;
    environment = {
      KEY_FILE = hubKey;
      FILESYSTEM = "/nix";
      EXTRA_FILESYSTEMS = "/persist";
    };
  };
  systemd.services.beszel-agent.unitConfig.ConditionPathExists = hubKey;
}
