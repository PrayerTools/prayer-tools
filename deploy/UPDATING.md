# Updating this server

Ubuntu installs its security updates on its own every morning (`unattended-upgrades`). Everything else on this list waits for someone to run it:

- Ubuntu's ordinary bug-fix updates
- Docker and Caddy, which come from their makers' own package sources
- a reboot after a kernel update

The login message shows how many updates are waiting and whether a reboot is needed. Run these as the `deploy` user, which can use `sudo`. Update the test droplet (`prayertools-test`) first: it is set up the same way, so a new version that causes trouble shows there before production gets it.

## 1. See what is waiting

```sh
sudo apt update
apt list --upgradable
```

## 2. Caddy (a blip of a second or two)

```sh
sudo apt install --only-upgrade caddy
caddy version
systemctl is-active caddy
```

The package restarts Caddy, which reloads its config and certificates from `/etc/caddy`.

## 3. Docker (about a minute of downtime)

Upgrading Docker restarts its service, which stops and starts every container: the admin app, both public server processes and the worker. They come back on their own, but the sites are down meanwhile, so pick a quiet hour.

```sh
sudo apt install --only-upgrade docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

Then check that all four containers are up and healthy:

```sh
cd /srv/prayertools
docker compose ps
for p in 3000 3001 3002; do curl -s localhost:$p/_health/ready; echo; done
```

Each health line should say `"status":"ok"`. If a container is missing, `docker compose up -d` starts it again.

## 4. Everything at once

```sh
sudo apt upgrade
```

This includes Caddy and Docker, with the same restarts as above, and Ubuntu's bug-fix updates.

## 5. Reboot when asked

After a kernel update, `/var/run/reboot-required` exists and the login message says a restart is required:

```sh
ls /var/run/reboot-required && sudo reboot
```

The server is back in about a minute; the containers and Caddy start on their own. Sign in again and run the checks from step 3.

## What updates itself elsewhere

- **The app containers** carry their own system packages from their base images. They are rebuilt on every push to `main` and reach production with the next `server-*` release tag.
- **The database** is DigitalOcean's managed Postgres. DigitalOcean updates it in its weekly maintenance window, Thursdays at 22:25 UTC.
