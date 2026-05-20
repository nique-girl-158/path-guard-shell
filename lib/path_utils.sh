# shellcheck shell=bash
# Small helpers used by path_guard.sh and the test runner.

split_path() {
  local value="$1"
  local part
  local old_ifs="$IFS"
  local -a parts=()
  IFS=':'
  read -r -a parts <<< "$value"
  IFS="$old_ifs"
  for part in "${parts[@]}"; do
    printf '%s\n' "$part"
  done
}

join_path() {
  local out=""
  local part
  for part in "$@"; do
    if [[ -z "$out" ]]; then
      out="$part"
    else
      out="${out}:${part}"
    fi
  done
  printf '%s\n' "$out"
}

clean_path() {
  local value="$1"
  local part
  local seen_part
  local duplicate
  local -a kept=()
  local -a seen=()
  while IFS= read -r part; do
    [[ -z "$part" ]] && continue
    duplicate=0
    for seen_part in "${seen[@]}"; do
      if [[ "$seen_part" == "$part" ]]; then
        duplicate=1
        break
      fi
    done
    if [[ "$duplicate" -eq 0 ]]; then
      kept+=("$part")
      seen+=("$part")
    fi
  done < <(split_path "$value")
  join_path "${kept[@]}"
}

check_missing() {
  local value="$1"
  local part
  local missing=0
  while IFS= read -r part; do
    [[ -z "$part" ]] && continue
    if [[ "$part" != /* ]]; then
      continue
    fi
    if [[ ! -d "$part" ]]; then
      printf 'path_guard: missing directory: %s\n' "$part" >&2
      missing=1
    fi
  done < <(split_path "$value")
  return "$missing"
}
