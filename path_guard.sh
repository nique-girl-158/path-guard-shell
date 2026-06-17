#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/path_utils.sh
source "${SCRIPT_DIR}/lib/path_utils.sh"

CONFIG_FILE="${SCRIPT_DIR}/config/path_guard.json"
MODE="print"
CONFIG_WARN_MISSING="true"

usage() {
  cat <<'EOF'
Usage: path_guard.sh [options]

Options:
  --check         Print warnings and exit 1 when missing directories exist.
  --export        Print an export PATH=... line for eval.
  --config FILE   Read settings from FILE.
  --help          Show this help.

Without --check or --export, the cleaned PATH is printed.
EOF
}

read_config() {
  local file="$1"
  local value
  if [[ ! -f "$file" ]]; then
    printf 'path_guard: config not found: %s\n' "$file" >&2
    return 1
  fi
  value="$(grep -E '"warn_missing"[[:space:]]*:' "$file" | head -n 1 || true)"
  if [[ -n "$value" ]]; then
    CONFIG_WARN_MISSING="${value##*: }"
    CONFIG_WARN_MISSING="${CONFIG_WARN_MISSING%,}"
    CONFIG_WARN_MISSING="${CONFIG_WARN_MISSING%\"}"
    CONFIG_WARN_MISSING="${CONFIG_WARN_MISSING#\"}"
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --check)
      MODE="check"
      shift
      ;;
    --export)
      MODE="export"
      shift
      ;;
    --config)
      if [[ $# -lt 2 ]]; then
        printf 'path_guard: --config needs a file\n' >&2
        exit 2
      fi
      CONFIG_FILE="$2"
      shift 2
      ;;
    --help)
      usage
      exit 0
      ;;
    *)
      printf 'path_guard: unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! read_config "$CONFIG_FILE"; then
  exit 1
fi

cleaned="$(clean_path "${PATH:-}")"
missing_status=0
if [[ "$CONFIG_WARN_MISSING" == "true" ]]; then
  check_missing "$cleaned" || missing_status=$?
fi

case "$MODE" in
  check)
    printf '%s\n' "$cleaned"
    if [[ "$missing_status" -ne 0 ]]; then
      exit 1
    fi
    ;;
  export)
    printf 'export PATH=%q\n' "$cleaned"
    ;;
  *)
    printf '%s\n' "$cleaned"
    ;;
esac
