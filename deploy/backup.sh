#!/usr/bin/env bash
# Nightly database dump. Dumps the prayertools database in pg_dump's custom
# format, uploads it to the bucket named in backup.env, and tells the heartbeat
# monitor how it went. Lives beside backup.env on the droplet and runs from
# cron; progress goes to backup.log.
# Restore: pg_restore --no-owner -d <database URL> <file>
set -uo pipefail
cd "$(dirname "$0")"

get() { grep -E "^$1=" backup.env | tail -1 | cut -d= -f2-; }
log() { echo "$(date -u +%FT%TZ) $*" >> backup.log; }
heartbeat() {
  local url; url=$(get BACKUP_HEARTBEAT_URL)
  [ -n "$url" ] || return 0
  curl -fsS -m 20 -G "${url%%\?*}" --data-urlencode "status=$1" --data-urlencode "msg=$2" --data-urlencode "ping=" > /dev/null 2>&1 || log "heartbeat not delivered"
}
fail() { log "FAILED: $*"; heartbeat down "$*"; exit 1; }

exec 9> .backup.lock
flock -n 9 || { log "another dump is running"; exit 0; }

endpoint=$(get BACKUP_S3_ENDPOINT)
case $endpoint in http*) ;; *) endpoint="https://$endpoint" ;; esac
bucket=$(get BACKUP_S3_BUCKET)
region=$(sed -E 's#^https?://s3\.([^.]+)\..*#\1#' <<< "$endpoint")
name="prayertools-$(date -u +%Y%m%dT%H%M%SZ).dump"
tmp=$(mktemp -d /var/tmp/pt-backup.XXXXXX)
trap 'rm -rf "$tmp"' EXIT

docker run --rm --user "$(id -u):$(id -g)" -e PGURL="$(get BACKUP_DATABASE_URL)" -v "$tmp:/out" \
  postgres:18-alpine sh -c 'pg_dump "$PGURL" -Fc -f "/out/$0"' "$name" >> backup.log 2>&1 || fail "pg_dump"
size=$(stat -c %s "$tmp/$name" 2>/dev/null || echo 0)
[ "$size" -gt 1000 ] || fail "the dump is empty"

docker run --rm -v "$tmp:/in:ro" \
  -e AWS_ACCESS_KEY_ID="$(get BACKUP_S3_ACCESS_KEY_ID)" -e AWS_SECRET_ACCESS_KEY="$(get BACKUP_S3_SECRET_ACCESS_KEY)" \
  -e AWS_DEFAULT_REGION="$region" -e AWS_REQUEST_CHECKSUM_CALCULATION=when_required -e AWS_RESPONSE_CHECKSUM_VALIDATION=when_required \
  amazon/aws-cli s3 cp "/in/$name" "s3://$bucket/prayer-tools/$name" --endpoint-url "$endpoint" --no-progress >> backup.log 2>&1 || fail "upload"

log "uploaded prayer-tools/$name ($size bytes)"
heartbeat up "OK $size bytes"
