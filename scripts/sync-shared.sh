#!/usr/bin/env bash
# Vendors shared/<domain>/ into every skill that uses it, as skills/<name>/scripts/rbshared/.
# Skills must be self-contained once installed (~/.claude/skills/<name>/ etc.), so the
# canonical copy at shared/ is copied in rather than imported across directories.
#
#   scripts/sync-shared.sh          # copy shared/rekordbox -> each consumer's scripts/rbshared
#   scripts/sync-shared.sh --check  # exit 1 if any vendored copy has drifted (used by validate)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="${ROOT}/shared/rekordbox"
# A skill consumes the shared rekordbox code if any of its scripts reference rbshared.
CONSUMERS=()
while IFS= read -r f; do
  CONSUMERS+=("$(basename "$(dirname "$(dirname "$f")")")")
done < <(grep -l 'rbshared' "${ROOT}"/skills/*/scripts/*.py 2>/dev/null | sort -u)
CONSUMERS=($(printf '%s\n' "${CONSUMERS[@]}" | sort -u))

check=0
[[ "${1:-}" == "--check" ]] && check=1
drift=0

for name in "${CONSUMERS[@]}"; do
  dest="${ROOT}/skills/${name}/scripts/rbshared"
  if [[ "$check" == "1" ]]; then
    if ! diff -rq -x __pycache__ -x '*.pyc' "$SRC" "$dest" >/dev/null 2>&1; then
      echo "error: skills/${name}/scripts/rbshared drifted from shared/rekordbox (run scripts/sync-shared.sh)" >&2
      drift=1
    fi
  else
    mkdir -p "$dest"
    rsync -a --delete --exclude __pycache__ --exclude '*.pyc' "${SRC}/" "${dest}/"
    echo "synced shared/rekordbox -> skills/${name}/scripts/rbshared"
  fi
done

exit "$drift"
