#!/usr/bin/env bash
#
# Prayer.Tools — release wrapper around fastlane (fastlane/Fastfile).
#
#   ./release.sh beta    [both|ios|android] [track]   testing build: TestFlight / Play internal (or alpha, beta)
#   ./release.sh release [both|ios|android] [bump]    production build: App Store review / Play production
#   ./release.sh build   [both|ios|android] [beta|release]   signed build only, no upload
#   ./release.sh verify  [both|ios|android]           check the store keys and the next build number
#
# Build numbers come from the stores. beta and release first move pubspec to
# the next version if the current one has been released on that platform
# (bump: patch by default, or minor / major), and commit it; release tags the
# commit app-<platform>-<version> once it's uploaded. Push the commit and
# tags yourself: git push --follow-tags
#
# Self-contained: it finds a Ruby (rbenv if present, else Homebrew's) and
# installs the gems on demand, so no manual `bundle install` is needed. Needs
# fastlane/.env and android/key.properties (see the .example files and the
# README's Releasing section).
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
# glitchtip-cli's installer puts it in ~/.local/bin.
[ -d "$HOME/.local/bin" ] && export PATH="$PATH:$HOME/.local/bin"
command -v bundle >/dev/null 2>&1 || { echo "error: bundler not found (brew install ruby)" >&2; exit 1; }

# Gems live in apps/mobile/vendor (gitignored).
export BUNDLE_PATH="$here/vendor/bundle"
export BUNDLE_GEMFILE="$here/Gemfile"
# Keep the output to the release itself (update with `bundle update fastlane`).
export FASTLANE_SKIP_UPDATE_CHECK=1 FASTLANE_HIDE_CHANGELOG=1 FASTLANE_HIDE_TIMESTAMP=1

fl() {
  (
    cd "$here"
    bundle check >/dev/null 2>&1 || bundle install
    bundle exec fastlane "$@"
  )
}

usage() {
  echo "usage: ./release.sh beta    [both|ios|android] [internal|alpha|beta]" >&2
  echo "       ./release.sh release [both|ios|android] [patch|minor|major]" >&2
  echo "       ./release.sh build   [both|ios|android] [beta|release]" >&2
  echo "       ./release.sh verify  [both|ios|android]" >&2
  exit 1
}

cmd="${1:-}"
target="${2:-both}"
extra="${3:-}"

case "$target" in
  both)    platforms=(android ios) ;;   # Android first: it's quick, and fails fast.
  ios)     platforms=(ios) ;;
  android) platforms=(android) ;;
  *)       usage ;;
esac
if [ "${#platforms[@]}" -eq 2 ] && [ "$(uname)" != "Darwin" ]; then
  echo "note: iOS needs macOS and Xcode; building Android only." >&2
  platforms=(android)
fi
[ "${platforms[*]}" = "ios" ] && [ "$(uname)" != "Darwin" ] && { echo "error: iOS needs macOS and Xcode" >&2; exit 1; }
csv="$(IFS=,; echo "${platforms[*]}")"

case "$cmd" in
  beta)
    fl prepare_version platforms:"$csv"
    for p in "${platforms[@]}"; do
      if [ "$p" = android ]; then fl android beta track:"${extra:-internal}"; else fl ios beta; fi
    done
    ;;
  release)
    fl prepare_version platforms:"$csv" bump:"${extra:-patch}"
    for p in "${platforms[@]}"; do fl "$p" release; done
    echo "Push the version commit and the release tags: git push --follow-tags"
    ;;
  build)
    case "${extra:-beta}" in beta) prod=false ;; release) prod=true ;; *) usage ;; esac
    for p in "${platforms[@]}"; do fl "$p" build production:"$prod"; done
    ;;
  verify)
    for p in "${platforms[@]}"; do fl "$p" verify; done
    ;;
  *) usage ;;
esac
