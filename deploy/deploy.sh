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

# Polls a process's readiness route until it answers ready from this release:
# ready <port> <tries>, two seconds apart. A reported migration failure ends
# the wait at once. `last` keeps the final answer for the log.
last=
ready() {
  local out code body release
  for _ in $(seq 1 "$2"); do
    out=$(curl -s -m 5 -w '\n%{http_code}' "http://127.0.0.1:$1/_health/ready" || true)
    code=${out##*$'\n'}
    body=$(tr -d ' \n' <<< "${out%$'\n'*}")
    last="$code $body"
    if [ "$code" = 200 ]; then
      # Images built without a release report none; any other release is an older container.
      release=$(grep -o '"release":"[^"]*"' <<< "$body" | cut -d'"' -f4 || true)
      if [ -z "$release" ] || [[ $release == "$tag"* ]]; then return 0; fi
    fi
    if grep -q '"reason":"migrations_failed"' <<< "$body"; then return 1; fi
    sleep 2
  done
  return 1
}

set_tag "$tag"

log "stopping the worker"
dc stop worker

log "starting the admin app"
dc up -d admin || rollback "the admin app did not start"
ready 3000 150 || rollback "the admin app did not become ready ($last)"

log "starting the public server and the worker"
dc up -d || rollback "the containers did not start"
ready 3001 30 || rollback "the public server did not become ready ($last)"
ready 3002 30 || rollback "the second public server process did not become ready ($last)"

sleep 5
[ -n "$(docker compose ps -q --status running worker)" ] || rollback "the worker is not running"

# Keeps only this release's images and the previous release's, for rollback.
keep="^($tag|${prev:-$tag})\$"
for app in admin public worker; do
  docker image ls --format '{{.Tag}}' "${prefix:-prayertools-}$app" \
    | grep -v -E -e "$keep" -e '^<none>$' \
    | sed "s|^|${prefix:-prayertools-}$app:|" \
    | xargs -r docker image rm >> "$LOG" 2>&1 || true
done
docker image prune -f >> "$LOG" 2>&1 || true

log "deployed $tag"
