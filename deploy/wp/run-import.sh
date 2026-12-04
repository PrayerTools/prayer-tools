#!/bin/sh
# Runs the WordPress importer (index.ts), its checks (check.ts) or the
# confirmation step (confirmations.ts) from the deployed admin image, with the
# backup's files in /srv/wp. Lives in /srv/wp on the droplet, beside refresh.sh.
# The importer is the one built into the image; a /srv/wp/wp-import folder,
# when present, is used in its place.
# Usage: run-import.sh index.ts [--blogs 1,2] [--replace] | run-import.sh check.ts [...]
# WP_LEGACY_STAND_INS and WP_IMPORT_DEBUG are passed on when set.
script=$1; shift
cd /srv/prayertools
img=$(docker compose config --images | grep "/admin:")
src=
[ -d /srv/wp/wp-import ] && src="-v /srv/wp/wp-import:/app/scripts/wp-import:ro"
exec docker run --rm --name wp-import --network prayertools_default \
  --env-file admin.env \
  -e WP_DATABASE_URL=mysql://root:dev@wp-mariadb:3306/wp_prod \
  -e WP_UPLOADS_DIR=/data/wp-uploads -e WP_PLUGINS_DIR=/data/wp-plugins \
  -e CHECK_ORIGIN=http://public:3000 -e WP_IMPORT_DEBUG -e WP_LEGACY_STAND_INS \
  -e MAIL_OUTBOX_PUBLIC_KEY=$(grep -E "^MAIL_OUTBOX_PUBLIC_KEY=" /srv/prayertools/public.env | cut -d= -f2-) \
  $src -v /srv/wp:/data:ro -v /srv/wp/data:/app/.data \
  -w /app --entrypoint bun "$img" run "scripts/wp-import/$script" "$@"
