# Run inside `nix develop`. Order: dns, terraform, hosts.
set dotenv-load
set dotenv-path := "melchor/.env"

default:
    @just --list

dns *args:
    octodns-sync --config-file=dns/config.yaml {{args}}

tf *args="plan":
    cd melchor && TF_VAR_cloudflare_token=$CLOUDFLARE_API_TOKEN terraform {{args}}

# TMPDIR: macOS limits socket paths, and nix develop's is too long.
# Apply a NixOS host; mode `test` lasts until the next reboot
deploy host mode="switch":
    TMPDIR=/tmp nixos-rebuild {{mode}} --flake .#{{host}} --target-host vic@{{host}}.m.env.lu --build-host vic@core.m.env.lu --sudo

ssh host user="vic":
    ssh -t vic@{{host}}.m.env.lu {{ if user == "vic" { "" } else { "sudo machinectl shell " + user + "@" } }}

media:
    ssh vic@media.m.env.lu 'test $(hostname) = media'
    cd melchor/hosts/media && scp -r compose.yaml homepage inbox proxy.nft vic@media.m.env.lu:
    ssh vic@media.m.env.lu 'sudo install -m644 proxy.nft /etc/media-proxy.nft && sudo nft -f /etc/media-proxy.nft && sudo docker compose up -d --build'

play:
    ssh vic@play.m.env.lu 'test $(hostname) = play'
    cd melchor/hosts/play && scp compose.yaml play.nft ../../../lock/play/hermes.md ../../../lock/play/life.md vic@play.m.env.lu:
    ssh vic@play.m.env.lu 'sudo install -m644 play.nft /etc/play.nft && sudo nft -f /etc/play.nft && sudo install -m444 hermes.md /home/hermes/workspace/AGENTS.md && sudo install -o hermes -g hermes -m600 life.md /home/hermes/.hermes/profiles/lucas/SOUL.md && sudo docker compose up -d'

secret host name:
    cd melchor/hosts/{{host}}/secrets && nix run github:ryantm/agenix -- -e {{name}}.age

install host:
    nixos-anywhere --flake .#{{host}} --target-host root@{{host}}.m.env.lu --build-on remote
