# Mirror of the fklub.dk Minecraft config

This folder is a copy of what runs on `fklub.dk`, so the server config also lives
on a local disk. Live copies:

- `/srv/infra/projects/minecraft/` - compose.yml, backup.sh, update.sh, README.md
- `/srv/infra/host/systemd/minecraft-backup.{service,timer}`
- `/srv/infra/caddy/Caddyfile` - the `mc.fklub.dk` block, mirrored in caddy/ here
- `/etc/minecraft/minecraft.env` - secrets and member names, deliberately not mirrored; env.example shows the keys

To reinstall on the host, copy this folder there and run `sudo sh install.sh`.
