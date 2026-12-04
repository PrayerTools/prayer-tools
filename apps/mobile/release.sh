#!/usr/bin/env bash
#
# Prayer.Tools — release wrapper around fastlane (Android).
#
#   ./release.sh bump [build|patch|minor|major]   bump pubspec's version (default: build number)
#   ./release.sh build [track]                    build a signed AAB only, no upload
#   ./release.sh deploy [track]                   build + upload to a Play track
#   ./release.sh release [track]                  bump the build number, then deploy
#
# track: internal (default) | alpha (closed testing) | beta (open testing) | production
# Every track except production keeps the Gallery and Debug screens.
#
# Typical flow:
#   ./release.sh release              # next build to internal testing
#   ./release.sh bump minor && ./release.sh deploy production
#
# Self-contained: it finds a Ruby (rbenv if present, else Homebrew's) and
# installs android/'s gems on demand, so no manual `bundle install` is needed.
# Needs android/key.properties and PLAY_SERVICE_ACCOUNT_JSON in
# android/fastlane/.env (see the .example files and the README).
#
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

# --- Ruby toolchain --------------------------------------------------------
if ! command -v rbenv >/dev/null 2>&1; then
  for d in "$HOME/.rbenv/bin" /opt/homebrew/bin /usr/local/bin; do
    if [ -x "$d/rbenv" ]; then export PATH="$d:$PATH"; break; fi
  done
fi
if command -v rbenv >/dev/null 2>&1; then
  export PATH="$(rbenv root)/shims:$PATH"
elif [ -x /opt/homebrew/opt/ruby/bin/ruby ]; then
  export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
fi
command -v bundle >/dev/null 2>&1 || { echo "error: bundler not found (brew install ruby)" >&2; exit 1; }

# Run a fastlane lane in android/, installing its gems first if any are missing.
fl() {
  (
    cd "$here/android"
    bundle check >/dev/null 2>&1 || bundle install
    bundle exec fastlane android "$@"
  )
}

cmd="${1:-}"
arg="${2:-}"

case "$cmd" in
  bump)    fl bump type:"${arg:-build}" ;;
  build)   fl build track:"${arg:-internal}" ;;
  deploy)  fl deploy track:"${arg:-internal}" ;;
  release) fl bump type:build && fl deploy track:"${arg:-internal}" ;;
  *)
    echo "usage: ./release.sh bump [build|patch|minor|major]" >&2
    echo "       ./release.sh {build|deploy|release} [internal|alpha|beta|production]" >&2
    exit 1
    ;;
esac
