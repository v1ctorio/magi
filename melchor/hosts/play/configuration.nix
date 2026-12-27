{ lib, pkgs, ... }:
{
  imports = [ ./services.nix ];

  networking.hostName = "play";
  systemd.network.networks."10-private" = {
    matchConfig.Path = "pci-0000:00:12.0";
    address = [ "10.69.4.30/24" ];
    routes = [ { Gateway = "10.69.4.1"; } ];
  };

  # Data lives on its own disk, formatted on first boot.
  fileSystems."/persist" = {
    device = "/dev/vdb";
    fsType = "ext4";
    autoFormat = true;
  };
  environment.persistence."/persist".directories = [ "/var/lib" "/srv" "/home" ];

  # Notes and Mitra have no login: only Core's Caddy, which asks for a passkey,
  # reaches them. The Madrid LAN gets SSH only. Tailscale arrives as 10.69.4.2.
  networking.firewall.extraInputRules = lib.mkForce ''
    ip saddr 10.69.4.10 accept
    ip saddr 10.69.4.0/24 tcp dport != { 3000, 3001 } accept
    ip saddr 192.168.68.0/24 tcp dport 22 accept
  '';

  # Long-running agents (T3 Code, agent CLIs) run as their own user, without sudo.
  # They install themselves as user services, so they need linger and nix-ld.
  users.users.agent = { isNormalUser = true; linger = true; };
  programs.nix-ld.enable = true;
  environment.systemPackages = with pkgs; [ nodejs tmux gh ];
}
