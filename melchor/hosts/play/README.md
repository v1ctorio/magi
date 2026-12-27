# Play

NixOS guest at `10.69.4.30` for notes, Hermes, the Mitra calendar and
long-running agents. Push DNS first (`just dns --doit` adds `play.m`), then
`just tf apply`, set its address and SSH key in the Proxmox console,
`just install play` and `just deploy play`. Deploy Core too for its routes.
`/srv`, `/var/lib` and `/home` live on the second disk.

| Address | What | Sign-in |
|---|---|---|
| https://notes.m.env.lu | SilverBullet over the vault | Pocket ID passkey, through Core's Caddy |
| https://mitra.m.env.lu | Mitra calendar | Same |
| https://hermes.m.env.lu | Hermes Webapp, Desktop and Mobile | Nous Portal; Caddy only adds HTTPS |

Notes and Mitra have no login, so only Core reaches their ports. Everything
else is open to the private network and Tailscale; the Madrid LAN gets SSH.

## Vault

`/srv/vault` is the Obsidian vault as plain files. The `livesync` container
syncs it both ways with CouchDB on Core, so Obsidian and SilverBullet edit the
same notes. Hermes reads all of it and writes only to `agent/`. See `hermes.md`.

Connect it once. In Obsidian, LiveSync → Copy setup URI, then on Play:

```sh
img=ghcr.io/vrtmrz/livesync-cli:1.0.58-cli
run="sudo podman run --rm -i -u 900:900 -e HOME=/data -v /srv/livesync:/data $img"
$run init-settings /data/.livesync/settings.json
printf '%s\n' 'setup-uri-passphrase' | $run setup 'obsidian://setuplivesync?settings=…'
sudo systemctl restart podman-livesync
```

The daemon then fills the empty vault. Don't delete files in bulk: deletions
replicate to every device.

## Hermes

Hermes installs, updates and configures itself as the `hermes` user, like on
any Linux box. Nix only gives that user read access to the vault (write in
`agent/`) and links `hermes.md` as `~/workspace/AGENTS.md`.

```sh
sudo -iu hermes
curl -fsSL https://hermesagent.com/install.sh | bash
hermes setup                  # pick openai-codex (ChatGPT subscription)
hermes auth add nous          # Webapp and Mobile sign-in
```

Add to `~/.hermes/config.yaml`:

```yaml
terminal: { cwd: /home/hermes/workspace }
webapp: { enabled: true, host: 10.69.4.30, port: 9120 }
dashboard: { trusted_proxies: [10.69.4.10] }
mcp_servers: { mitra: { url: http://10.69.4.30:3001/api/mcp } }
```

Then `hermes webapp register --public-url https://hermes.m.env.lu` and
`hermes gateway install` (a user service). In Hermes Mobile, choose a
self-hosted server: `https://hermes.m.env.lu`.

## Agents

Start long jobs here and close the laptop. T3 Code runs as a user service:

```sh
curl -fsSL https://t3.codes/install.sh | sh
t3 up --lan    # direct over Tailscale; or sign in to T3 Connect
t3 pair
```

Install agent CLIs the same way (Claude Code, Codex). `tmux` is there for
plain sessions.
