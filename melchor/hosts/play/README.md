# Play

Notes (`notes.m`), the Mitra calendar (`mitra.m`), Hermes (`hermes.m`) and
long-running agents. Install: `just dns --doit`, `just tf apply`, address and
SSH key in the Proxmox console, `just install play`, `just deploy play`,
`just deploy core`.

## Vault

In Obsidian, LiveSync → Copy setup URI. Then on Play:

```sh
run="sudo podman run --rm -i -u 900:900 -e HOME=/data -v /srv/livesync:/data ghcr.io/vrtmrz/livesync-cli:1.0.58-cli"
$run init-settings /data/.livesync/settings.json
echo 'passphrase' | $run setup 'obsidian://setuplivesync?settings=…'
sudo systemctl restart podman-livesync
```

Deletions replicate to every device.

## Hermes

```sh
sudo -iu hermes
curl -fsSL https://hermesagent.com/install.sh | bash
hermes setup                  # model: openai-codex (ChatGPT subscription)
hermes auth add nous          # Webapp and Mobile sign-in
hermes config set terminal.cwd /home/hermes/workspace
hermes config set webapp.host 10.69.4.30
hermes config set dashboard.trusted_proxies '[10.69.4.10]'
hermes config set browser.executable_path /etc/profiles/per-user/hermes/bin/chromium
hermes config set browser.cloud_provider local   # else Nous picks Browser Use cloud
hermes mcp add mitra --url http://10.69.4.30:3001/api/mcp
hermes webapp register --public-url https://hermes.m.env.lu
hermes gateway install
```

## Agents

```sh
sudo -iu agent
curl -fsSL https://t3.codes/install.sh | sh
t3 up --lan    # or sign in to T3 Connect
t3 pair
```
