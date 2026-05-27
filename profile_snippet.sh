#!/usr/bin/env bash
# Optional .profile integration. Adjust PATH_GUARD_HOME for your checkout.
PATH_GUARD_HOME="${HOME}/src/path-guard-shell"

if [[ -x "${PATH_GUARD_HOME}/path_guard.sh" ]]; then
  cleaned_path="$("${PATH_GUARD_HOME}/path_guard.sh")"
  if [[ -n "$cleaned_path" ]]; then
    export PATH="$cleaned_path"
  fi
fi
