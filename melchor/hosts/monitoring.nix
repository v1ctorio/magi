# Beszel agent for every guest. The Hub on Core connects to port 45876.
{
  services.beszel.agent = {
    enable = true;
    environment = {
      KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE0+2LD80N9kTZLFWkG2nxesbjUrP4uXx0ZTKwnNoLmI";
      FILESYSTEM = "/nix";
      EXTRA_FILESYSTEMS = "/persist";
    };
  };
}
