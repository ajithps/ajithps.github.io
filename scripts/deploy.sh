#!/usr/bin/env bash
# Build and publish the site (GitHub Pages: Settings > Pages > Deploy from a branch = gh-pages).
#
#   scripts/deploy.sh build [--no-serve] [hugo server flags]
#       Freshly check out gh-pages into .tools/gh-pages-checkout (refuses if that
#       checkout still holds an unpushed commit), build the production site into
#       public/ with the pinned Hugo, then preview it locally (production mode:
#       minified, no drafts) at http://localhost:1313/. Ctrl+C stops the preview.
#       --no-serve skips the preview.
#   scripts/deploy.sh commit
#       Copy public/ onto that gh-pages checkout and commit it there. Nothing is
#       pushed.
#   scripts/deploy.sh push [-y]
#       Plain `git push origin gh-pages` of the commit made above (never forced).
#
# Env: DEPLOY_REMOTE=<url>   push target (default: origin)
#      DEPLOY_BRANCH=<name>  target branch (default: gh-pages)
#      DEPLOY_ANY_BRANCH=1   allow build/commit from a branch other than master
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib-hugo.sh

target="${DEPLOY_BRANCH:-gh-pages}"
stamp=.tools/last-build
dir=.tools/gh-pages-checkout
usage() { awk 'NR > 1 && /^#/ { print; next } NR > 1 { exit }' "$0" | sed 's/^# \{0,1\}//' >&2; exit 1; }

check_source() {
  local b; b="$(git branch --show-current)"
  if [[ "${DEPLOY_ANY_BRANCH:-0}" != 1 && "$b" != master ]]; then
    echo "You are on '$b'. Use master (or set DEPLOY_ANY_BRANCH=1)." >&2; exit 1
  fi
  if [[ -n "$(git status --porcelain)" ]]; then
    echo "Working tree has uncommitted changes; commit or stash them first." >&2; exit 1
  fi
}

# Fresh checkout of the target branch at $dir. Refuses to throw away a commit
# that was made by `commit` but not yet pushed.
sync_checkout() {
  local remote="${DEPLOY_REMOTE:-$(git remote get-url origin)}"
  if [[ -d "$dir/.git" ]] && git -C "$dir" rev-parse -q --verify HEAD >/dev/null; then
    local range="origin/$target..HEAD"
    git -C "$dir" rev-parse -q --verify "origin/$target" >/dev/null || range="HEAD"
    if [[ -n "$(git -C "$dir" rev-list "$range")" ]]; then
      echo "The local '$target' checkout has an unpushed commit. Run: scripts/deploy.sh push" >&2
      echo "(or delete $dir to discard it)." >&2
      exit 1
    fi
  fi
  rm -rf "$dir"
  mkdir -p .tools
  if git ls-remote --exit-code --heads "$remote" "$target" >/dev/null 2>&1; then
    echo "Checking out '$target' from the remote..."
    git clone -q --branch "$target" --single-branch "$remote" "$dir"
  else
    echo "Branch '$target' does not exist on the remote yet; it will be created on push."
    git init -q -b "$target" "$dir"; git -C "$dir" remote add origin "$remote"
  fi
}

cmd_build() {
  local serve=1 extra=()
  for a in "$@"; do [[ "$a" == --no-serve ]] && serve=0 || extra+=("$a"); done
  check_source
  if git submodule status | grep -qE '^[-+U]'; then
    echo "Submodules are not initialised or out of sync (git submodule update --init)." >&2; exit 1
  fi
  sync_checkout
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
    echo "Previewing the production build at http://localhost:1313/ (Ctrl+C to stop; then run: scripts/deploy.sh commit)"
    # Must render to memory: `hugo server` otherwise writes to disk and would
    # overwrite public/ with localhost URLs. With --renderToMemory, public/ keeps
    # the real baseURL and is the exact artifact that `commit` copies.
    exec "$bin" server --renderToMemory --environment production --minify --gc "${extra[@]}"
  fi
}

cmd_commit() {
  check_source
  [[ -f "$stamp" && -e public/index.html ]] || { echo "No build found. Run: scripts/deploy.sh build" >&2; exit 1; }
  if [[ "$(cat "$stamp")" != "$(git rev-parse HEAD)" ]]; then
    echo "public/ was built from a different commit than HEAD. Run: scripts/deploy.sh build" >&2; exit 1
  fi

  [[ -d "$dir/.git" ]] || { echo "No '$target' checkout. Run: scripts/deploy.sh build" >&2; exit 1; }
  if [[ -n "$(git -C "$dir" status --porcelain)" ]]; then
    echo "The '$target' checkout has uncommitted changes. Run: scripts/deploy.sh build" >&2; exit 1
  fi

  find "$dir" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
  cp -a public/. "$dir"/
  git -C "$dir" add -A
  if git -C "$dir" diff --cached --quiet; then echo "Nothing to commit: '$target' already matches the build."; return 0; fi
  git -C "$dir" diff --cached --stat | tail -n 5
  git -C "$dir" commit -q -m "Deploy $(git rev-parse --short HEAD) ($(date -u +%Y-%m-%dT%H:%M:%SZ))"
  echo "Committed to the local '$target' checkout. Review it, then run: scripts/deploy.sh push"
}

cmd_push() {
  local yes=0
  for a in "$@"; do [[ "$a" == -y ]] && yes=1 || usage; done
  [[ -d "$dir/.git" ]] || { echo "Nothing to push. Run: scripts/deploy.sh commit" >&2; exit 1; }
  local remote; remote="$(git -C "$dir" remote get-url origin)"
  local range="origin/$target..HEAD"
  git -C "$dir" rev-parse -q --verify "origin/$target" >/dev/null || range="HEAD"
  if [[ -z "$(git -C "$dir" rev-list "$range")" ]]; then echo "Nothing to push: '$target' is up to date."; return 0; fi
  git -C "$dir" log --oneline "$range"
  if [[ $yes != 1 ]]; then
    read -r -p "Push the above to '$target' on $remote? [y/N] " ans
    [[ "$ans" == y || "$ans" == Y ]] || { echo "Aborted."; exit 1; }
  fi
  git -C "$dir" push origin "$target"
  echo "Pushed. Pages usually updates within a minute or two."
}

sub="${1:-}"; shift || true
case "$sub" in
  build)  cmd_build "$@" ;;
  commit) cmd_commit "$@" ;;
  push)   cmd_push "$@" ;;
  *)      usage ;;
esac
