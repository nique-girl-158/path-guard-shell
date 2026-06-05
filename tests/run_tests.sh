#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=../lib/path_utils.sh
source "${ROOT_DIR}/lib/path_utils.sh"

failures=0

assert_equal() {
  local expected="$1"
  local actual="$2"
  local label="$3"
  if [[ "$expected" != "$actual" ]]; then
    printf 'FAIL: %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual" >&2
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$label"
  fi
}

test_dedupes_entries() {
  local result
  result="$(clean_path "/usr/bin:/bin:/usr/bin:/bin")"
  assert_equal "/usr/bin:/bin" "$result" "duplicate entries are removed"
}

test_ignores_empty_segments() {
  local result
  result="$(clean_path "/usr/bin::/bin:")"
  assert_equal "/usr/bin:/bin" "$result" "empty segments are ignored"
}

test_keeps_order() {
  local result
  result="$(clean_path "/bin:/usr/bin:/bin")"
  assert_equal "/bin:/usr/bin" "$result" "first occurrence wins"
}

test_missing_directory_warning() {
  local temp_dir
  local missing
  local status=0
  local output
  temp_dir="$(mktemp -d)"
  missing="${temp_dir}/gone"
  output="$(check_missing "/usr/bin:${missing}" 2>&1)" || status=$?
  assert_equal "1" "$status" "missing directory returns 1"
  if [[ "$output" != *"missing directory"* ]]; then
    printf 'FAIL: missing directory warning text\n' >&2
    failures=$((failures + 1))
  else
    printf 'ok: missing directory warning text\n'
  fi
  rm -rf "$temp_dir"
}

test_config_file_exists() {
  local config="${ROOT_DIR}/config/path_guard.json"
  if [[ ! -f "$config" ]]; then
    printf 'FAIL: config file exists\n' >&2
    failures=$((failures + 1))
  else
    printf 'ok: config file exists\n'
  fi
}

test_dedupes_entries
test_ignores_empty_segments
test_keeps_order
test_missing_directory_warning
test_config_file_exists

if [[ "$failures" -ne 0 ]]; then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi

printf 'all tests passed\n'
