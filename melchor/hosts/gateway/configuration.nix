{ ... }:
{
  imports = [
    ../common.nix
    ./disks.nix
    ./network.nix
  ];

  networking.hostName = "gateway";
  boot.loader.grub.enable = true;
  boot.loader.grub.configurationLimit = 5;
  fileSystems."/persist".neededForBoot = true;
  environment.persistence."/persist" = {
    directories = [ "/var/lib/nixos" "/var/log" ];
    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
    ];
  };
  services.openssh.hostKeys = [
    { path = "/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
  ];
  security.sudo.wheelNeedsPassword = false;
}
