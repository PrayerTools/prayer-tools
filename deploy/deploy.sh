#!/usr/bin/env bash
# Deploys one build: deploy.sh <image tag>. Lives beside the Compose files on
# the droplet. With IMAGE_PREFIX set in .env the images are pulled from that
# registry first; a registry token on stdin signs in for the pull.
#
# Order: the worker stops, the admin app starts and applies migrations, then
# the public server and the worker start. A release that fails its checks is
# replaced by the previously deployed tag. Progress goes to deploy.log.
set -uo pipefail
cd "$(dirname "$0")"
LOG=deploy.log

# The deploy carries on when the SSH session that started it drops.
trap '' HUP PIPE

log() {
  local line
  line="$(date -u +%FT%TZ) $*"
  echo "$line" >> "$LOG"
  echo "$line" 2>/dev/null || true
}
fail() { log "FAILED: $*"; exit 1; }

tag=${1:-}
[[ $tag =~ ^[0-9a-f]{7,40}$ ]] || fail "usage: deploy.sh <commit hash>"

exec 9> .deploy.lock
flock -n 9 || fail "another deploy is running"

token=
if [ ! -t 0 ]; then IFS= read -r -t 5 token || true; fi

env_get() { grep -E "^$1=" .env 2>/dev/null | tail -1 | cut -d= -f2- || true; }
set_tag() {
  if grep -q '^TAG=' .env 2>/dev/null; then sed -i "s|^TAG=.*|TAG=$1|" .env; else echo "TAG=$1" >> .env; fi
}
dc() { docker compose "$@" >> "$LOG" 2>&1; }

prefix=$(env_get IMAGE_PREFIX)
prev=$(env_get TAG)
log "deploying $tag (running: ${prev:-nothing})"

if [ -n "$prefix" ]; then
  registry=${prefix%%/*}
  if [ -n "$token" ]; then
    printf '%s' "$token" | docker login "$registry" -u deploy --password-stdin >> "$LOG" 2>&1 || fail "registry sign-in"
  fi
  TAG=$tag dc pull admin public worker
  pulled=$?
  [ -n "$token" ] && docker logout "$registry" >> "$LOG" 2>&1
  [ $pulled -eq 0 ] || fail "could not pull images for $tag; nothing was changed"
fi

rollback() {
  if [ -z "$prev" ] || [ "$prev" = "$tag" ]; then
    dc up -d
    fail "$1; no earlier release to return to"
  fi
  log "$1; returning to $prev"
  set_tag "$prev"
  dc up -d
  fail "release $tag was rolled back"
}

# The admin app has no readiness route, so the outcome of its boot migrations
# is read from its log, and its front page must then answer.
admin_ready() {
  local out code
  for _ in $(seq 1 90); do
    out=$(docker compose logs --no-log-prefix admin 2>&1 || true)
    if grep -q 'Migration failed' <<< "$out"; then return 1; fi
    if grep -qE 'Migrations complete|Migrations already up-to-date' <<< "$out"; then
      code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' http://127.0.0.1:3000/ || true)
      [ "$code" = 200 ] && return 0
    fi
    sleep 2
  done
  return 1
}

public_ready() {
  local base host code
  base=$(grep -E '^PT_SITE_BASE_HOST=' public.env | cut -d= -f2-)
  host=$(grep -E '^PT_API_HOST=' public.env | cut -d= -f2-)
  for _ in $(seq 1 30); do
    code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' -H "Host: ${host:-api.$base}" http://127.0.0.1:3001/v1/openapi.json || true)
    [ "$code" = 200 ] && return 0
    sleep 2
  done
  return 1
}

set_tag "$tag"

log "stopping the worker"
dc stop worker

# A fresh container every time, so its log holds this boot only.
log "starting the admin app"
dc up -d --force-recreate admin || rollback "the admin app did not start"
admin_ready || rollback "the admin app did not become ready"

log "starting the public server and the worker"
dc up -d || rollback "the containers did not start"
public_ready || rollback "the public server did not become ready"

sleep 5
[ -n "$(docker compose ps -q --status running worker)" ] || rollback "the worker is not running"

# Images no container uses are removed after a week; the previous release stays for rollback.
docker image prune -af --filter "until=168h" >> "$LOG" 2>&1 || true

log "deployed $tag"
