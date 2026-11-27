#!/usr/bin/env bash
# Usage: scripts/new-post.sh <slug>   e.g. scripts/new-post.sh triton-basics
set -euo pipefail
cd "$(dirname "$0")/.."
slug="${1:?usage: new-post.sh <slug>}"
[[ "$slug" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || { echo "slug: lowercase letters, digits, hyphens" >&2; exit 1; }
dir="content/tech/$slug"
[[ -e "$dir" ]] && { echo "$dir already exists" >&2; exit 1; }

# Try each generator and keep the first output that really is a UUID (a broken
# shim, such as the Windows Store python3 stub, must not win).
new_uuid() {
  local re='^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' out gen
  gen_uuidgen() { uuidgen; }
  gen_proc()    { cat /proc/sys/kernel/random/uuid; }
  gen_pwsh()    { powershell.exe -NoProfile -Command '[guid]::NewGuid().ToString()'; }
  gen_python()  { python3 -c 'import uuid; print(uuid.uuid4())'; }
  for gen in gen_uuidgen gen_proc gen_pwsh gen_python; do
    out="$("$gen" 2>/dev/null | tr -d '\r' | head -n1)" || true
    if [[ "$out" =~ $re ]]; then echo "$out"; return 0; fi
  done
  echo "no UUID generator found" >&2; return 1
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
