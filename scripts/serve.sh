#!/usr/bin/env bash
# Local preview: scripts/serve.sh [extra hugo server flags]
# Runs `hugo server -D` (drafts included) with the Hugo version pinned in
# .hugo-version, downloading it into .tools/hugo if needed.
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/lib-hugo.sh
ensure_hugo
echo "Using $("$bin" version | cut -d' ' -f1-2)"
exec "$bin" server -D "$@"
