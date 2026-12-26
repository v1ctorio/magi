{ hermes-agent, ... }:
let
  ip = "10.69.4.30";
in
{
  imports = [ hermes-agent.nixosModules.default ];

  # The Obsidian vault as plain files, synced both ways with LiveSync on Core.
  # Group vault can write it. Only agent/ is writable for Hermes.
  users.users.vault = { isSystemUser = true; group = "vault"; uid = 900; };
  users.groups.vault.gid = 900;
  systemd.tmpfiles.rules = [
    "d /srv/vault 2770 vault vault - -"
    "d /srv/vault/agent 2770 vault vault - -"
    "d /srv/livesync 0700 vault vault - -"
    "d /srv/mitra 0700 root root - -"
  ];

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

  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true;
    workingDirectory = "/var/lib/hermes/workspace";
    documents."AGENTS.md" = ./hermes.md;
    mcpServers.mitra.url = "http://${ip}:3001/api/mcp";
    settings = {
      # Desktop and mobile apps connect here. Remote binds require sign-in.
      webapp = { enabled = true; host = ip; port = 9120; public_url = "https://hermes.m.env.lu"; };
      dashboard.trusted_proxies = [ "10.69.4.10" ];
    };
  };
  users.users.hermes.extraGroups = [ "vault" ];
  # The unit runs with ProtectSystem=strict, so the vault is read-only except agent/.
  systemd.services.hermes-agent.serviceConfig.ReadWritePaths = [ "/srv/vault/agent" ];
}
