# For looking up the login only. Gateway itself uses the hash in configuration.nix.
let
  extra = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE2d0KnkgQFBV0yrXYcexN5M4yy3uFv6Y0ae+tW+UbFT";
in
{
  "adguard.age".publicKeys = (import ../../../../identity.nix).sshKeys ++ [ extra ];
}
