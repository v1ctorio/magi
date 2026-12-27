# Media

Terraform boots Debian 13. SSH in as `vic@10.69.4.20`.

1. Install `qemu-guest-agent` and [Docker Engine with Compose](https://docs.docker.com/engine/install/debian/).
2. Mount `/dev/disk/by-id/virtio-media-appdata` at `/srv/appdata` and `virtio-media-library` at `/srv/data` via `/etc/fstab`. Format only new, empty disks as ext4.
3. In `sudo systemctl edit docker`, add `RequiresMountsFor=/srv/appdata /srv/data` under `[Unit]`. Verify both mounts before starting Docker.
4. Install `proxy.nft` as `/etc/media-proxy.nft` and `proxy.conf` as `/etc/systemd/system/docker.service.d/media-proxy.conf`. Run `sudo systemctl daemon-reload && sudo nft -f /etc/media-proxy.nft` before publishing ports. Only Core can reach Homepage and Bazarr.
5. Copy `compose.yaml` and `homepage/` to `/home/vic`. Create its bind directories as UID/GID 1000 and run `sudo docker compose up -d` there.
6. Finish Jellyfin setup over `ssh -N -L 8096:127.0.0.1:8096 vic@10.69.4.20`. Then set `JELLYFIN_IP=10.69.4.20` in the guest's `.env` and rerun Compose. Gateway relays LAN discovery on UDP 7359.

## Downloads

Select `Magi 1080p ES` in Sonarr and Radarr. Prowlarr syncs Milnueve to both.
Check H&R in Milnueve before removing anything. Each completed torrent needs
96 hours of seeding in 14 days, regardless of ratio or freeleech.

Set minimum free space to 51200 MiB in both apps. Cap releases at 25600 MiB
in Sonarr and 12288 MiB in Radarr. Limit qBittorrent to two active downloads,
leave seeding unlimited and disable automatic removal in both apps.

## Homepage

Open https://home.m.env.lu. Bazarr sits behind Core's Caddy, which asks for a
Pocket ID passkey. The rest are reached directly at
`http://media.m.env.lu:<port>`. Sonarr, Radarr and Prowlarr have no login on
purpose: nothing here is reachable from the internet.

Widget keys live in root-only `/home/vic/homepage.env` on Media. Set
`HOMEPAGE_VAR_SONARR`, `HOMEPAGE_VAR_RADARR`, `HOMEPAGE_VAR_PROWLARR` to their
API keys and `HOMEPAGE_VAR_QBITTORRENT` to the admin password. After rotation
run `sudo docker compose up -d homepage`.
