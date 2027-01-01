{ config, pkgs, ... }:
{
  age.secrets = {
    cloudflare-token.file = ./secrets/cloudflare-token.age;
    vikunja.file = ./secrets/vikunja.age;
    pocket-id.file = ./secrets/pocket-id.age;
    tinyauth.file = ./secrets/tinyauth.age;
    couchdb = { file = ./secrets/couchdb.age; owner = "couchdb"; };
  };

  services.caddy = {
    enable = true;
    # DNS-01 works without opening inbound ports.
    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
      hash = "sha256-tubXIDCJnO2mvdnPlZclwDhNGaeeYLSt7lnni3+pXDo=";
    };
    environmentFile = config.age.secrets.cloudflare-token.path;
    globalConfig = "acme_dns cloudflare {env.CLOUDFLARE_API_TOKEN}";
    virtualHosts = let
      # Only for apps without a login of their own: ask for a Pocket ID passkey first.
      # services with a login are reached directly
      private = upstream: {
        extraConfig = ''
          forward_auth :3000 {
            uri /api/auth/caddy
          }
          reverse_proxy ${upstream}
        '';
      };
      media = port: "media.m.env.lu:${toString port}";
      play = port: "play.m.env.lu:${toString port}";
    in {
      "id.m.env.lu".extraConfig = "reverse_proxy :1411";
      "auth.m.env.lu".extraConfig = "reverse_proxy :3000";
      "beszel.m.env.lu".extraConfig = "reverse_proxy :8090";
      "vikunja.m.env.lu".extraConfig = "reverse_proxy :3456";
      "git.m.env.lu".extraConfig = "reverse_proxy :3100";
      "obsidian.m.env.lu".extraConfig = "reverse_proxy :5984";
      "home.m.env.lu".extraConfig = "reverse_proxy ${media 8082}";
      "bazarr.m.env.lu" = private (media 6767);
      "inbox.m.env.lu" = private (media 8083);
      "notes.m.env.lu" = private (play 3000);
      "mitra.m.env.lu" = private (play 3001);
      "hermes.m.env.lu".extraConfig = "reverse_proxy ${play 9120}";
      "monica.m.env.lu".extraConfig = "reverse_proxy ${play 3002}";
      "t3.m.env.lu".extraConfig = "reverse_proxy ${play 3773}"; # T3 Code; pairing is its login
      "p3.m.env.lu".extraConfig = "reverse_proxy ${play 3774}"; # p3 as Hermes; pairing is its login
    };
  };

  # Passkey sign-in (OIDC) for every app.
  services.pocket-id = {
    enable = true;
    settings = { APP_URL = "https://id.m.env.lu"; HOST = "127.0.0.1"; TRUST_PROXY = true; ANALYTICS_DISABLED = true; };
    credentials.ENCRYPTION_KEY = config.age.secrets.pocket-id.path;
  };

  # Caddy's forward_auth asks Tinyauth, which signs in with Pocket ID. Its cookie covers *.m.env.lu.
  services.tinyauth = {
    enable = true;
    environmentFile = config.age.secrets.tinyauth.path; # client ID and secret from Pocket ID
    settings = {
      APPURL = "https://auth.m.env.lu";
      SERVER_ADDRESS = "127.0.0.1";
      AUTH_SECURECOOKIE = true;
      AUTH_SESSIONEXPIRY = 2592000;
      OAUTH_AUTOREDIRECT = "pocketid";
      OAUTH_PROVIDERS_POCKETID_NAME = "Pocket ID";
      OAUTH_PROVIDERS_POCKETID_AUTHURL = "https://id.m.env.lu/authorize";
      OAUTH_PROVIDERS_POCKETID_TOKENURL = "https://id.m.env.lu/api/oidc/token";
      OAUTH_PROVIDERS_POCKETID_USERINFOURL = "https://id.m.env.lu/api/oidc/userinfo";
      OAUTH_PROVIDERS_POCKETID_REDIRECTURL = "https://auth.m.env.lu/api/oauth/callback/pocketid";
      OAUTH_PROVIDERS_POCKETID_SCOPES = "openid email profile";
    };
  };
  # agenix doesn't restart services when a secret changes.
  systemd.services.tinyauth.restartTriggers = [ ./secrets/tinyauth.age ];

  services.vikunja = {
    enable = true;
    address = "127.0.0.1";
    frontendScheme = "https";
    frontendHostname = "vikunja.m.env.lu";
    environmentFiles = [ config.age.secrets.vikunja.path ];
  };

  services.forgejo = {
    enable = true;
    settings = {
      server = { DOMAIN = "git.m.env.lu"; ROOT_URL = "https://git.m.env.lu/"; HTTP_ADDR = "127.0.0.1"; HTTP_PORT = 3100; };
      service.DISABLE_REGISTRATION = true;
    };
  };

  # Obsidian LiveSync
  services.couchdb = {
    enable = true;
    extraConfigFiles = [ config.age.secrets.couchdb.path ];
    extraConfig = {
      couchdb = { single_node = true; max_document_size = 50000000; };
      chttpd = { require_valid_user = true; enable_cors = true; max_http_request_size = 4294967296; };
      chttpd_auth.require_valid_user = true;
      cors = { credentials = true; origins = "app://obsidian.md,capacitor://localhost,http://localhost"; };
      log.level = "warning";
    };
  };
}
