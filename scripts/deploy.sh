#!/usr/bin/env bash
# Build and publish the site (GitHub Pages: Settings > Pages > Deploy from a branch = gh-pages).
#
#   scripts/deploy.sh build [--no-serve] [hugo server flags]
#       Build the production site into public/ with the pinned Hugo, then preview
#       it locally (production mode: minified, no drafts) at http://localhost:1313/.
#       Ctrl+C stops the preview. --no-serve skips the preview.
#   scripts/deploy.sh push [-y]
#       Copy public/ onto the gh-pages branch, commit, and push normally
#       (never forced; a rejected push means someone else changed gh-pages).
#
# Env: DEPLOY_REMOTE=<url>   push target (default: origin)
#      DEPLOY_BRANCH=<name>  target branch (default: gh-pages)
#      DEPLOY_ANY_BRANCH=1   allow building/pushing from a branch other than master
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib-hugo.sh

target="${DEPLOY_BRANCH:-gh-pages}"
stamp=.tools/last-build
usage() { sed -n '2,13p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 1; }

check_source() {
  local b; b="$(git branch --show-current)"
  if [[ "${DEPLOY_ANY_BRANCH:-0}" != 1 && "$b" != master ]]; then
    echo "You are on '$b'. Use master (or set DEPLOY_ANY_BRANCH=1)." >&2; exit 1
  fi
  if [[ -n "$(git status --porcelain)" ]]; then
    echo "Working tree has uncommitted changes; commit or stash them first." >&2; exit 1
  fi
}

cmd_build() {
  local serve=1 extra=()
  for a in "$@"; do [[ "$a" == --no-serve ]] && serve=0 || extra+=("$a"); done
  check_source
  if git submodule status | grep -qE '^[-+U]'; then
    echo "Submodules are not initialised or out of sync (git submodule update --init)." >&2; exit 1
  fi
  ensure_hugo
  echo "Building with $("$bin" version | cut -d' ' -f1-2)..."
  rm -rf public
  "$bin" --gc --minify -d public
  for f in index.html CNAME .nojekyll sitemap.xml; do
    [[ -e public/$f ]] || { echo "build output is missing $f" >&2; exit 1; }
  done
  mkdir -p .tools; git rev-parse HEAD > "$stamp"
  echo "Built $(find public -type f | wc -l | tr -d ' ') files from $(git rev-parse --short HEAD) into public/."
  if [[ $serve == 1 ]]; then
    echo "Previewing the production build at http://localhost:1313/ (Ctrl+C to stop; then run: scripts/deploy.sh push)"
    # Served from memory with a localhost baseURL. public/ itself keeps the real
    # baseURL, so it is the exact artifact that `push` publishes.
    exec "$bin" server --environment production --minify --gc "${extra[@]}"
  fi
}

cmd_push() {
  local yes=0
  for a in "$@"; do [[ "$a" == -y ]] && yes=1 || usage; done
  check_source
  [[ -f "$stamp" && -e public/index.html ]] || { echo "No build found. Run: scripts/deploy.sh build" >&2; exit 1; }
  if [[ "$(cat "$stamp")" != "$(git rev-parse HEAD)" ]]; then
    echo "public/ was built from a different commit than HEAD. Run: scripts/deploy.sh build" >&2; exit 1
  fi

  local remote="${DEPLOY_REMOTE:-$(git remote get-url origin)}"
  local dir=.tools/gh-pages-checkout
  rm -rf "$dir"
  if git ls-remote --exit-code --heads "$remote" "$target" >/dev/null 2>&1; then
    git clone -q --branch "$target" --single-branch "$remote" "$dir"
  else
    echo "Branch '$target' does not exist on the remote yet; it will be created."
    git init -q -b "$target" "$dir"; git -C "$dir" remote add origin "$remote"
  fi

  find "$dir" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
  cp -a public/. "$dir"/
  git -C "$dir" add -A
  if git -C "$dir" diff --cached --quiet; then echo "Nothing to deploy: '$target' already matches the build."; rm -rf "$dir"; return 0; fi
  git -C "$dir" diff --cached --stat | tail -n 5

  if [[ $yes != 1 ]]; then
    read -r -p "Commit and push these changes to '$target' on $remote? [y/N] " ans
    [[ "$ans" == y || "$ans" == Y ]] || { echo "Aborted."; rm -rf "$dir"; exit 1; }
  fi
  git -C "$dir" commit -q -m "Deploy $(git rev-parse --short HEAD) ($(date -u +%Y-%m-%dT%H:%M:%SZ))"
  git -C "$dir" push origin "$target"
  rm -rf "$dir"
  echo "Pushed. Pages usually updates within a minute or two."
}

sub="${1:-}"; shift || true
case "$sub" in
  build) cmd_build "$@" ;;
  push)  cmd_push "$@" ;;
  *)     usage ;;
esac
