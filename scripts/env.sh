#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -d "$ROOT/.tools/bin" ]; then
  export PATH="$ROOT/.tools/bin:$PATH"
fi
if [ -f "$ROOT/.tools/terraformrc" ]; then
  export TF_CLI_CONFIG_FILE="$ROOT/.tools/terraformrc"
fi

if ! yc config get folder-id >/dev/null 2>&1; then
  return 1
fi

export TF_VAR_cloud_id="$(yc config get cloud-id)"
export TF_VAR_folder_id="$(yc config get folder-id)"
export YC_TOKEN="$(yc iam create-token)"
