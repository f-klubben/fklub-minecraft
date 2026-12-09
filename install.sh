#!/bin/sh
set -eu

SRC=$(cd "$(dirname "$0")" && pwd)
PROJECT=/srv/infra/projects/minecraft

install -d -m 755 "$PROJECT"
install -m 644 "$SRC/compose.yml" "$PROJECT/compose.yml"
install -m 644 "$SRC/README.md" "$PROJECT/README.md"
install -m 755 "$SRC/backup.sh" "$PROJECT/backup.sh"
install -m 755 "$SRC/update.sh" "$PROJECT/update.sh"

install -d -m 755 /srv/minecraft
chown 1031:1032 /srv/minecraft
install -d -m 750 /srv/backups/minecraft

install -d -m 700 /etc/minecraft
if [ ! -f /etc/minecraft/minecraft.env ]; then
	umask 077
	{
		echo "# Minecraft settings that must stay out of the public infra repo."
		echo "ENABLE_RCON=true"
		echo "RCON_PASSWORD=$(openssl rand -hex 24)"
		echo "ENABLE_WHITELIST=false"
		echo "OPS="
		echo "# Member Java profile names, comma separated."
		echo "WHITELIST="
	} > /etc/minecraft/minecraft.env
	chmod 600 /etc/minecraft/minecraft.env
fi

install -m 644 "$SRC/systemd/minecraft-backup.service" /srv/infra/host/systemd/minecraft-backup.service
install -m 644 "$SRC/systemd/minecraft-backup.timer" /srv/infra/host/systemd/minecraft-backup.timer
install -m 644 "$SRC/systemd/minecraft-backup.service" /etc/systemd/system/minecraft-backup.service
install -m 644 "$SRC/systemd/minecraft-backup.timer" /etc/systemd/system/minecraft-backup.timer
systemctl daemon-reload
systemctl enable --now minecraft-backup.timer

ufw allow 25565/tcp
ufw allow 25565/udp

docker compose -f "$PROJECT/compose.yml" up -d

echo "installed: docker logs -f minecraft"
