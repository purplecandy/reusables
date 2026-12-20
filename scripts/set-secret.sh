#!/usr/bin/env bash
# Sets one GitHub Actions secret in many repos, so a key lives in one place: your head.
# The value is asked once, hidden, and never printed or saved.
#
#   scripts/set-secret.sh OPENCODE_API_KEY owner/repo owner/other
#   scripts/set-secret.sh OPENCODE_API_KEY < repos.txt     # one repo per line, # comments ok
#   scripts/set-secret.sh --check OPENCODE_API_KEY owner/repo ...   # show which repos have it
#
# SECRET_VALUE=... skips the prompt. DRY_RUN=1 lists the repos without setting anything.
# Uses your gh login. Set GH_CONFIG_DIR first if these repos need another account.
set -euo pipefail

check=0
if [ "${1:-}" = "--check" ]; then check=1; shift; fi
name=${1:?"usage: set-secret.sh [--check] NAME owner/repo ... (or repos on stdin)"}
shift

repos=("$@")
if [ ${#repos[@]} -eq 0 ] && [ ! -t 0 ]; then
  while IFS= read -r line; do
    line=${line%%#*}
    line=${line//[[:space:]]/}
    [ -n "$line" ] && repos+=("$line")
  done
fi
if [ ${#repos[@]} -eq 0 ]; then
  echo "No repos given." >&2
  exit 2
fi

if [ $check -eq 1 ]; then
  for repo in "${repos[@]}"; do
    if when=$(gh secret list -R "$repo" --json name,updatedAt --jq ".[] | select(.name == \"$name\") | .updatedAt" 2>&1); then
      if [ -n "$when" ]; then echo "set      $repo (updated $when)"; else echo "missing  $repo"; fi
    else
      echo "error    $repo: $when"
    fi
  done
  exit 0
fi

if [ "${DRY_RUN:-}" = "1" ]; then
  for repo in "${repos[@]}"; do echo "would set $name in $repo"; done
  exit 0
fi

value=${SECRET_VALUE:-}
if [ -z "$value" ]; then
  read -rsp "Value for $name: " value < /dev/tty
  echo
fi
[ -n "$value" ] || { echo "Empty value, nothing set." >&2; exit 2; }

failed=0
for repo in "${repos[@]}"; do
  if out=$(printf '%s' "$value" | gh secret set "$name" -R "$repo" 2>&1); then
    echo "set      $repo"
  else
    echo "failed   $repo: $out"
    failed=1
  fi
done
unset value
exit $failed
