# Play

Notes (`notes.m`), the Mitra calendar (`mitra.m`), Hermes (`hermes.m`) and
long-running agents on Debian 13. Agents get no sudo: Vic installs packages.
After a change here, run `just play`.

## Setup

Terraform boots Debian 13. SSH in as `vic@play.m.env.lu`.

1. Install packages and [Docker Engine with Compose](https://docs.docker.com/engine/install/debian/):
   ```sh
   sudo apt install qemu-guest-agent acl systemd-container git curl tmux gh nodejs npm ripgrep \
     build-essential python3-venv unzip libatomic1 libasound2t64 \
     tigervnc-standalone-server xfce4-panel xfwm4 xfdesktop4 xfce4-settings xfce4-terminal \
     dbus-x11 x11-xserver-utils x11-utils x11-xkb-utils xauth fonts-dejavu-core
   ```
   The second line is Hermes' Agent Screen (`bots/desktop/runtime.py` in Hermes). With it,
   `libasound2t64` is the only library Hermes' Chromium lacks (`ldd …/chrome`).
2. Users and folders. Group vault writes the vault; Hermes reads it and writes only `agent/`:
   ```sh
   sudo groupadd -g 900 vault && sudo useradd -r -u 900 -g vault -M -s /usr/sbin/nologin vault
   sudo useradd -m -s /bin/bash hermes && sudo useradd -m -s /bin/bash agent
   sudo loginctl enable-linger hermes agent
   sudo install -d -o vault -g vault -m 2770 /srv/vault /srv/vault/agent
   sudo install -d -o vault -g vault -m 0700 /srv/livesync
   sudo install -d -m 0700 /srv/mitra
   sudo install -d -o hermes -g hermes /home/hermes/workspace
   sudo setfacl -m u:hermes:rX,d:u:hermes:rX /srv/vault
   sudo setfacl -m u:hermes:rwX,d:u:hermes:rwX,m::rwx,d:m::rwx /srv/vault/agent
   ```
3. `sudo timedatectl set-timezone Europe/Madrid`.
4. Install `play.conf` as `/etc/systemd/system/docker.service.d/play.conf` and run
   `sudo systemctl daemon-reload`. Then `just play` from the Mac.

## Vault

In Obsidian, LiveSync → Copy setup URI. Then on Play:

```sh
run="sudo docker run --rm -i -u 900:900 -e HOME=/data -v /srv/livesync:/data ghcr.io/vrtmrz/livesync-cli:1.0.58-cli"
$run init-settings /data/.livesync/settings.json
echo 'passphrase' | $run setup 'obsidian://setuplivesync?settings=…'
sudo docker compose restart livesync
```

Deletions replicate to every device.

## Hermes

Use `sudo machinectl shell hermes@`, not `sudo -iu`: user services need a real session.

```sh
curl -fsSL https://hermesagent.com/install.sh | bash -s -- --non-interactive --no-gateway-service
exec bash -l
hermes auth add openai-codex --no-browser   # ChatGPT subscription, device code
hermes config set model.provider openai-codex
hermes config set model.default gpt-6.3-astra
hermes config set terminal.cwd /home/hermes/workspace
hermes config set webapp.host 10.69.4.30
hermes config set dashboard.trusted_proxies '[10.69.4.10]'
hermes config set browser.cloud_provider local
hermes config set webapp.public_url https://hermes.m.env.lu
hermes config set dashboard.oauth.provider self-hosted
hermes config set dashboard.oauth.self_hosted.issuer https://id.m.env.lu
hermes config set dashboard.oauth.self_hosted.client_id <id>
hermes plugins disable nous
hermes gateway install        # User service
hermes webapp --no-open       # turns on webapp.enabled and restarts the gateway
hermes doctor
```

Mitra, without the `delete_*` and `create_calendar` tools:

```sh
hermes config set mcp_servers.mitra.url http://10.69.4.30:3001/api/mcp
hermes config set mcp_servers.mitra.tools.include '[get_context, get_overview, search_entries, get_entry, get_routines, create_entry, update_entry, update_entry_occurrence, relate_entries, unrelate_entries, complete_task]'
```

Sign-in is Pocket ID: a public PKCE client with callback
`https://hermes.m.env.lu/auth/callback`, limited to Vic. In Hermes Mobile:
address `https://hermes.m.env.lu`, method Browser.

### Media inbox

As Hermes, generate a dedicated key with `ssh-keygen -t ed25519 -f ~/.ssh/inbox`.
Configure SSH alias `magi-inbox` for `vic@10.69.4.20` with that identity,
`BatchMode yes` and a verified Media host key. On Media add the public key to
Vic's `authorized_keys` with this prefix on the same line:

```
from="10.69.4.30",restrict,command="sudo -n /usr/bin/docker compose exec -T -e INBOX_MODE=\"$SSH_ORIGINAL_COMMAND\" inbox python inbox_mcp.py"
```

As Hermes on Play:

```sh
hermes config set mcp_servers.inbox.command /usr/bin/ssh
hermes config set mcp_servers.inbox.args '["-T", "magi-inbox"]'
hermes mcp test inbox
systemctl --user restart hermes-gateway
```

## Agents

In `sudo machinectl shell agent@`:

```sh
curl -fsSL https://t3.codes/install.sh | sh
t3 up --lan --yes    # service on :3773, https://t3.m.env.lu through Core
t3 pair
```

Install Claude Code and Codex from T3's Welcome page (Set up), which also signs in.
