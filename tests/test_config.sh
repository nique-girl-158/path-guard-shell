#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="${ROOT_DIR}/config/path_guard.json"
status=0
output="$(PATH="/usr/bin:/bin" "${ROOT_DIR}/path_guard.sh" --config "$CONFIG" 2>&1)" || status=$?
if [[ "$status" -ne 0 ]]; then
  printf 'FAIL: expected config run to succeed, got %s\n' "$status" >&2
  exit 1
fi
if [[ "$output" != "/usr/bin:/bin" ]]; then
  printf 'FAIL: unexpected cleaned PATH: %s\n' "$output" >&2
  exit 1
fi
printf 'ok: config run\n'
