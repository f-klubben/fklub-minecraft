#!/bin/sh
set -eu

CONTAINER=minecraft
DATA=/srv/minecraft
DEST=/srv/backups/minecraft
KEEP=7

if [ "$(docker inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null || echo false)" != "true" ]; then
	echo "$CONTAINER is not running, skipping"
	exit 0
fi

mkdir -p "$DEST"
ARCHIVE="$DEST/world-$(date +%Y%m%d-%H%M).tar.gz"
# Flushing stops the world from changing mid-tar. On any exit: drop a partial
# archive and make sure saving resumes.
trap 'rc=$?; [ "$rc" -eq 0 ] || rm -f "$ARCHIVE"; docker exec "$CONTAINER" rcon-cli save-on >/dev/null 2>&1 || true' EXIT

docker exec "$CONTAINER" rcon-cli save-off
docker exec "$CONTAINER" rcon-cli save-all flush
sleep 3

# Every dimension lives inside world/, so that one directory is the whole save.
tar -czf "$ARCHIVE" -C "$DATA" world server.properties ops.json whitelist.json

ls -1t "$DEST"/world-*.tar.gz | tail -n "+$((KEEP + 1))" | xargs -r rm -f
