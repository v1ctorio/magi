{ pkgs, ... }:
let
  ip = "10.69.4.30";
in
{
  # The Obsidian vault as plain files, synced both ways with LiveSync on Core.
  # Group vault can write it. Hermes can read it and write only to agent/.
  users.users.vault = { isSystemUser = true; group = "vault"; uid = 900; };
  users.groups.vault.gid = 900;
  systemd.tmpfiles.rules = [
    "d /srv/vault 2770 vault vault - -"
    "d /srv/vault/agent 2770 vault vault - -"
    "d /srv/livesync 0700 vault vault - -"
    "d /srv/mitra 0700 root root - -"
    "A+ /srv/vault - - - - u:hermes:rX,d:u:hermes:rX"
    # Explicit masks: otherwise the inherited mask stays r-x from the rule above.
    "A+ /srv/vault/agent - - - - u:hermes:rwX,d:u:hermes:rwX,m::rwx,d:m::rwx"
    "d /home/hermes/workspace 0755 hermes users - -"
  ];

  # A copy, not a link: Hermes ignores context files that resolve outside the workspace.
  systemd.services.hermes-agents-md = {
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = "install -m 444 ${./hermes.md} /home/hermes/workspace/AGENTS.md";
  };

  virtualisation.oci-containers.containers = {
    livesync = {
      image = "ghcr.io/vrtmrz/livesync-cli:1.0.58-cli";
      user = "900:900";
      environment.HOME = "/data";
      cmd = [ "--vault" "/vault" "daemon" ];
      volumes = [ "/srv/livesync:/data" "/srv/vault:/vault" ];
      extraOptions = [ "--umask=0007" ];
    };

    # Calendar. One person, no sign-in: Core's Caddy asks for a passkey.
    # Sign-in (OIDC) would make Hermes' MCP need a token.
    mitra = {
      image = "ghcr.io/a11delavar/mitra:0.9.1";
      ports = [ "${ip}:3001:3000" ];
      volumes = [ "/srv/mitra:/app/data" ];
      environment.MITRA_URL = "https://mitra.m.env.lu";
    };
  };

  # The same vault in a browser or phone PWA.
  services.silverbullet = {
    enable = true;
    listenAddress = ip;
    spaceDir = "/srv/vault";
    user = "vault";
    group = "vault";
  };
  systemd.services.silverbullet.serviceConfig.UMask = "0007";

  # Hermes installs and configures itself as this user (see README).
  # Its own Chromium is a generic Linux build that cannot start on NixOS.
  users.users.hermes = { isNormalUser = true; linger = true; packages = [ pkgs.chromium ]; };
}
