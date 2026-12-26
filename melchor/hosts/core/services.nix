{ config, pkgs, ... }:
{
  age.secrets = {
    desec-token.file = ./secrets/desec-token.age;
    vikunja.file = ./secrets/vikunja.age;
    couchdb = { file = ./secrets/couchdb.age; owner = "couchdb"; };
  };

  services.caddy = {
    enable = true;
    # Certificates use deSEC DNS records, so nothing needs to be public.
    package = pkgs.caddy.withPlugins {
      plugins = [ "github.com/caddy-dns/desec@v1.1.1" ];
      hash = "sha256-fwndv7FwpZE6xGGjZscDqav/9oonf57+KCOe+5z8s9k=";
    };
    environmentFile = config.age.secrets.desec-token.path;
    globalConfig = "acme_dns desec {env.DESEC_TOKEN}";
    virtualHosts = {
      "beszel.m.env.lu".extraConfig = "reverse_proxy :8090";
      "vikunja.m.env.lu".extraConfig = "reverse_proxy :3456";
      "obsidian.m.env.lu".extraConfig = "reverse_proxy :5984";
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
