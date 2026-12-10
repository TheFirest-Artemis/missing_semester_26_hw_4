#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY="$ROOT/.ssh/hw4"

mkdir -p "$ROOT/.ssh"
chmod 700 "$ROOT/.ssh"

if [[ ! -f "$KEY" ]]; then
  ssh-keygen -t ed25519 -N "" -C "hw4" -f "$KEY"
fi

chmod 600 "$KEY"
chmod 644 "$KEY.pub"
cat "$KEY.pub"
