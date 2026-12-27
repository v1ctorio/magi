# Edit a secret: nix run github:ryantm/agenix -- -e cloudflare-token.age
let
  core = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBSexzJrK8irXY1sjLNP3csTFVEY55RbemMXd+Uh8adL";
  extra = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE2d0KnkgQFBV0yrXYcexN5M4yy3uFv6Y0ae+tW+UbFT";
  publicKeys = (import ../../../../identity.nix).sshKeys ++ [ core extra ];
in
{
  "cloudflare-token.age" = { inherit publicKeys; };
  "couchdb.age" = { inherit publicKeys; };
  "pocket-id.age" = { inherit publicKeys; };
  "tinyauth.age" = { inherit publicKeys; };
  "vikunja.age" = { inherit publicKeys; };
}
