#!/usr/bin/env bash
# Usage: scripts/new-post.sh <slug>   e.g. scripts/new-post.sh triton-basics
set -euo pipefail
cd "$(dirname "$0")/.."
slug="${1:?usage: new-post.sh <slug>}"
[[ "$slug" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "slug: lowercase letters, digits, hyphens" >&2; exit 1; }
dir="content/tech/$slug"
[[ -e "$dir" ]] && { echo "$dir already exists" >&2; exit 1; }

new_uuid() {
  if command -v uuidgen >/dev/null 2>&1; then uuidgen
  elif [[ -r /proc/sys/kernel/random/uuid ]]; then cat /proc/sys/kernel/random/uuid
  elif command -v python3 >/dev/null 2>&1; then python3 -c 'import uuid; print(uuid.uuid4())'
  elif command -v powershell.exe >/dev/null 2>&1; then powershell.exe -NoProfile -Command '[guid]::NewGuid().ToString()' | tr -d '\r'
  else echo "no UUID generator found" >&2; return 1
  fi
}
id="$(new_uuid | tr '[:upper:]' '[:lower:]')"
[[ -n "$id" ]] || exit 1

mkdir -p "$dir"
cat > "$dir/index.md" <<EOF
---
title: "${slug//-/ }"
date: $(date +%Y-%m-%dT%H:%M:%S%z | sed -E 's/([0-9]{2})$/:\1/')
draft: true
postid: "$id"
aliases:
  - /post/$id/
---
EOF
echo "$dir/index.md"
