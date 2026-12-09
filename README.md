# Minecraft

The game port is published on `0.0.0.0:25565`, TCP and UDP. Apache and Caddy only
serve HTTP, so the game port bypasses them. Docker publishes ports past ufw and
this host answers on 25565 from the internet, so there is no gate on it: the
whitelist is off and the slot limit is 100.

The one HTTP part is the OpenID callback. Compose publishes `127.0.0.1:8724` and
the `mc.fklub.dk` block in `caddy/Caddyfile` proxies `/callback` there, which
makes the provider redirect URI `https://mc.fklub.dk/callback`. Everything else
on that name answers with the server address.

The fabric-openid mod is released from its own repo with `./build.sh release`.
On the host, one script fetches the newest release, replaces the jar in
`/srv/minecraft/mods` and restarts the container:

```sh
sudo sh /srv/infra/projects/minecraft/update.sh
```

## World

Seed 1, because its spawn is inside a forest. The spawn square is levelled by
hand to grass at y=73 over 33×33 blocks with stone below, world spawn at
`160,74,160`, and the border is 10000 blocks wide (radius 5000) centred on it.
`SEED` in compose only matters when the world is created from scratch.


