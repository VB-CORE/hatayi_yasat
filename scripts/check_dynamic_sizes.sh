#!/usr/bin/env bash
# Fails when viewport-ratio sizing in lib/ grows (CLAUDE.md §6).
# Lower BASELINE whenever a usage is removed; never raise it.
set -euo pipefail

BASELINE=62

cd "$(dirname "$0")/.."

count=$(
  { grep -rEo --include='*.dart' \
      --exclude='web_size_extension.dart' \
      '(dynamic|webCapped|webFloored)(Width|Height)\(' lib || true; } |
    wc -l | tr -d '[:space:]'
)

if ((count > BASELINE)); then
  echo "Viewport-ratio sizing grew: $count usages, baseline is $BASELINE." >&2
  echo "Use design tokens or LayoutBuilder instead, see CLAUDE.md §6." >&2
  exit 1
fi

echo "Viewport-ratio sizing: $count usages (baseline $BASELINE)."
