#!/usr/bin/env bash
# Shared helper, sourced by serve.sh and deploy.sh (not run directly).
# ensure_hugo sets $bin to a repo-local Hugo (default .tools/hugo, gitignored),
# downloading the version pinned in .hugo-version and verifying its checksum if
# the binary is missing or the wrong version. Works on Git Bash, Linux, macOS.
# Expects the caller to have cd'd to the repo root.

ensure_hugo() {
  local version dir os ext exe arch
  version="$(tr -d '[:space:]' < .hugo-version)"
  [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "bad version in .hugo-version" >&2; return 1; }
  dir="${HUGO_DIR:-.tools/hugo}"

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) os=windows; ext=zip;    exe=hugo.exe ;;
    Linux)                os=linux;   ext=tar.gz; exe=hugo ;;
    Darwin)               os=darwin;  ext=tar.gz; exe=hugo ;;
    *) echo "unsupported OS: $(uname -s)" >&2; return 1 ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64)  arch=amd64 ;;
    aarch64|arm64) arch=arm64 ;;
    *) echo "unsupported CPU: $(uname -m)" >&2; return 1 ;;
  esac
  [[ "$os" == darwin ]] && arch=universal   # macOS releases are universal binaries

  bin="$dir/$exe"
  if [[ -x "$bin" ]] && "$bin" version 2>/dev/null | grep -q "v${version}"; then
    return 0
  fi

  local base="https://github.com/gohugoio/hugo/releases/download/v${version}"
  local file="hugo_${version}_${os}-${arch}.${ext}"
  local tmp want got
  tmp="$(mktemp -d)"
  echo "Downloading Hugo ${version} (${os}-${arch})..."
  curl -fsSL -o "$tmp/$file" "$base/$file"
  curl -fsSL -o "$tmp/checksums.txt" "$base/hugo_${version}_checksums.txt"
  want="$(grep " $file\$" "$tmp/checksums.txt" | cut -d' ' -f1)"
  if command -v sha256sum >/dev/null 2>&1; then got="$(sha256sum "$tmp/$file" | cut -d' ' -f1)"
  else got="$(shasum -a 256 "$tmp/$file" | cut -d' ' -f1)"; fi
  if [[ -z "$want" || "$got" != "$want" ]]; then
    echo "checksum verification failed for $file" >&2; rm -rf "$tmp"; return 1
  fi
  mkdir -p "$dir"
  if [[ "$ext" == zip ]]; then
    powershell.exe -NoProfile -Command "Expand-Archive -Force -LiteralPath '$(cygpath -w "$tmp/$file")' -DestinationPath '$(cygpath -w "$dir")'"
  else
    tar -xzf "$tmp/$file" -C "$dir"
  fi
  chmod +x "$bin" 2>/dev/null || true
  rm -rf "$tmp"
}
