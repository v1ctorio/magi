{ config, pkgs, ... }:
{
  age.secrets = {
    cloudflare-token.file = ./secrets/cloudflare-token.age;
    vikunja.file = ./secrets/vikunja.age;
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
    virtualHosts = {
      "beszel.m.env.lu".extraConfig = "reverse_proxy :8090";
      "vikunja.m.env.lu".extraConfig = "reverse_proxy :3456";
      "obsidian.m.env.lu".extraConfig = "reverse_proxy :5984";
      "home.m.env.lu".extraConfig = "reverse_proxy 10.69.4.20:8082";
      "tv.m.env.lu".extraConfig = "reverse_proxy 10.69.4.20:8096";
    };
  };

  services.vikunja = {
    enable = true;
    address = "127.0.0.1";
    frontendScheme = "https";
    frontendHostname = "vikunja.m.env.lu";
    environmentFiles = [ config.age.secrets.vikunja.path ];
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
