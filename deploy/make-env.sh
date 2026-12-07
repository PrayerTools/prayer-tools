#!/usr/bin/env bash
# Writes admin.env, public.env and worker.env beside this script, with freshly
# generated secrets. Reads four database URLs from stdin, one per line:
#   1. the admin-role pool   2. the app-role pool
#   3. a direct, unpooled connection as the app role
#   4. a direct, unpooled connection as the admin role
# The admin app uses the pools. The public server and the worker connect
# directly and reuse prepared statements, which PgBouncer can't carry across a
# schema change; both restart after every migration. Pool sizes fit the 1 GB
# database plan: 25 connections, about 16 left after DigitalOcean's own. Two
# public processes at 4 each, the worker at 1 + 2 plus its listen connection,
# and the pt-app and pt-admin pools at 2 each.
# Usage: make-env.sh <site base host> <admin host>
#   e.g. make-env.sh do.prayer.tools app.do.prayer.tools
# Mail points at the `mailpit` service; replace those lines with a provider's
# keys to send real mail. public.env's MAIL_OUTBOX_PUBLIC_KEY is filled in
# afterwards, from the key the admin app's Admin → Email page shows.
set -euo pipefail
cd "$(dirname "$0")"

base=$1
admin_host=$2
for f in admin.env public.env worker.env; do
  if [ -e "$f" ]; then echo "$f exists; not overwriting" >&2; exit 1; fi
done

read -r admin_db
read -r app_db
read -r app_direct
read -r admin_direct

rand() { openssl rand -base64 32; }
jwt=$(rand); flow=$(rand); oauth=$(rand); webhook=$(rand); pt=$(rand)
enc=$(openssl rand -hex 32)
umask 077

mail="MAIL_TRANSPORT=smtp
SMTP_HOST=mailpit
SMTP_PORT=1025
MAIL_DOMAIN=mail.$base"

# The admin image is built without env, so every runtimeConfig key whose env
# name Nuxt doesn't map on its own is also given under its NUXT_ name.
# The __Host- cookie prefix keeps other hosts on the domain, the sites, from
# setting the admin app's cookies.
cat > admin.env <<EOF
NODE_ENV=production
APP_TITLE=Prayer.Tools
NUXT_APP_NAME=Prayer.Tools
NUXT_PUBLIC_APP_NAME=Prayer.Tools
NUXT_PUBLIC_SITE_URL=https://$admin_host
NUXT_PUBLIC_COOKIE_PREFIX=__Host-pt_admin_
DATABASE_URL=$admin_db
NUXT_DATABASE_URL=$admin_db
APP_DATABASE_URL=$app_db
NUXT_APP_DATABASE_URL=$app_db
JWT_SECRET=$jwt
NUXT_JWT_SECRET=$jwt
NUXT_SECRET_ENCRYPTION_KEY=$enc
NUXT_TENANT_FLOW_SECRET=$flow
OAUTH_CONSENT_COOKIE_SECRET=$oauth
NUXT_OAUTH_CONSENT_COOKIE_SECRET=$oauth
OAUTH_ALLOW_DCR=true
NUXT_OAUTH_ALLOW_DYNAMIC_CLIENT_REGISTRATION=true
MAIL_WEBHOOK_SECRET=$webhook
PT_SECRET=$pt
PT_SITE_BASE_HOST=$base
PT_ADMIN_URL=https://$admin_host
$mail
SMTP_FROM=noreply@$base
SMTP_FROM_NAME=Prayer.Tools
INBOX_SLUG_ADDRESSES=true
MARKETING_THROTTLE_PER_MINUTE=300
CLOUDFLARE_FALLBACK_ORIGIN=sites.$base
EOF

cat > public.env <<EOF
NODE_ENV=production
APP_DATABASE_URL=$app_direct
DB_PREPARE=true
DB_POOL_MAX=4
PT_SECRET=$pt
PT_SITE_BASE_HOST=$base
PT_SITE_SCHEME=https
PT_ADMIN_URL=https://$admin_host
PT_TRUST_PROXY=true
MAIL_OUTBOX_PUBLIC_KEY=
INBOX_SLUG_ADDRESSES=true
EOF

cat > worker.env <<EOF
NODE_ENV=production
DATABASE_URL=$admin_direct
APP_DATABASE_URL=$app_direct
DB_PREPARE=true
DB_POOL_ADMIN=1
DB_POOL_APP=2
PT_SECRET=$pt
PT_SITE_BASE_HOST=$base
PT_SITE_SCHEME=https
PT_ADMIN_URL=https://$admin_host
NUXT_SECRET_ENCRYPTION_KEY=$enc
$mail
MAIL_LISTEN_DATABASE_URL=$app_direct
CLOUDFLARE_FALLBACK_ORIGIN=sites.$base
INBOX_SLUG_ADDRESSES=true
LOG_LEVEL=info
EOF

echo "wrote admin.env public.env worker.env"
