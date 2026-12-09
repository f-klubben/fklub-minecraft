#!/bin/sh
set -eu

MODS=/srv/minecraft/mods
URL=https://github.com/f-klubben/fabric-openid/releases/latest/download/fabric-openid.jar

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

since=$(date -u +%Y-%m-%dT%H:%M:%SZ)
curl -fsSL -o "$tmp/fabric-openid.jar" "$URL"

rm -f "$MODS"/fabric-openid-*.jar
install -m 644 -o 1031 -g 1032 "$tmp/fabric-openid.jar" "$MODS/fabric-openid.jar"

docker restart minecraft >/dev/null

tries=0
while ! docker logs --since "$since" minecraft 2>&1 | grep -q 'Done ('; do
	tries=$((tries + 1))
	if [ "$tries" -ge 60 ]; then
		echo "the server did not finish starting; run docker logs minecraft" >&2
		exit 1
	fi
	sleep 2
done

docker logs --since "$since" minecraft 2>&1 |
	grep -E 'Loading [0-9]+ mods|fabric-openid|EntrypointException|Done \('
