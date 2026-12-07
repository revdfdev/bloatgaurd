#!/usr/bin/env bash
# Enforce feature boundaries from AGENTS.md.
#   scripts/check-imports.sh                   fail on any violation not in the baseline
#   scripts/check-imports.sh --write-baseline  record today's violations (adopting an existing repo)
# The baseline (scripts/check-imports.baseline) only shrinks: fix a violation, then remove its line.
set -euo pipefail
cd "$(dirname "$0")/.."
baseline=scripts/check-imports.baseline
found=$({ grep -rHoE "^import '[^']+'" lib/app/modules 2>/dev/null || true; } | sed -E "s#^([^:]+):import '(.*)'#\1 \2#" | while read -r file imp; do
  mod=$(sed -nE 's#^lib/app/modules/([^/]+)/.*#\1#p' <<<"$file")
  target=$(sed -nE 's#.*app/modules/([^/]+)/.*#\1#p' <<<"$imp")
  if [ -n "$target" ] && [ "$target" != "$mod" ]; then
    echo "$file -> $imp: imports feature '$target' (share through core/, data/ or services/)"
  fi
  if [[ "$file" == */views/* && "$imp" == *app/data/providers/* ]]; then
    echo "$file -> $imp: views use controllers, not data/providers"
  fi
done | sort -u)

if [ "${1:-}" = "--write-baseline" ]; then
  printf '%s\n' "$found" | sed '/^$/d' > "$baseline"
  echo "baseline: $(grep -c . "$baseline" || true) violation(s) recorded in $baseline"
  exit 0
fi

known=$( [ -f "$baseline" ] && sort -u "$baseline" || true )
new=$(comm -23 <(printf '%s\n' "$found" | sed '/^$/d') <(printf '%s\n' "$known" | sed '/^$/d'))
fixed=$(comm -13 <(printf '%s\n' "$found" | sed '/^$/d') <(printf '%s\n' "$known" | sed '/^$/d'))
[ -n "$fixed" ] && { echo "fixed, remove from $baseline:"; sed 's/^/  /' <<<"$fixed"; }
if [ -n "$new" ]; then printf '%s\n' "$new"; echo "$(grep -c . <<<"$new") new import violation(s)"; exit 1; fi
echo "imports ok$( [ -n "$known" ] && echo " ($(grep -c . <<<"$known") known in baseline)")"
[ -z "$fixed" ]
