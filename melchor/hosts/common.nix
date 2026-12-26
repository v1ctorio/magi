{ modulesPath, pkgs, ... }:
let
  identity = import ../../identity.nix;
in
{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ./monitoring.nix
  ];

  users.users.${identity.username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = identity.sshKeys;
  };

  networking = {
    useDHCP = false;
    useNetworkd = true;
    enableIPv6 = false;
    nameservers = [ "1.1.1.1" "9.9.9.9" ];
    nftables.enable = true;
    # Trust the private network and the M LAN.
    firewall.extraInputRules = "ip saddr { 10.69.4.0/24, 192.168.68.0/24 } accept";
  };

  services.qemuGuest.enable = true;

  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "en_US.UTF-8";

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  services.openssh = {
    enable = true;
    openFirewall = false;
    hostKeys = [
      { path = "/persist/etc/ssh/ssh_host_ed25519_key"; type = "ed25519"; }
    ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.journald.extraConfig = ''
    SystemMaxUse=256M
    RuntimeMaxUse=64M
  '';

  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    htop
    jq
    dnsutils
    tcpdump
  ];

  boot.loader.grub.configurationLimit = 5;
  fileSystems."/persist".neededForBoot = true;
  environment.persistence."/persist" = {
    directories = [ "/var/log" ];
    files = [ "/etc/machine-id" ];
  };
  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.05";
}
