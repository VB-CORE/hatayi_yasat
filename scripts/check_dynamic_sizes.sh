#!/usr/bin/env bash
# Fails when the number of viewport-ratio calls in lib/ differs from BASELINE
# (CLAUDE.md §6): growth is banned, and a removal must lower BASELINE so the
# freed slot cannot be reused.
#
# Counts only calls to dynamicWidth/Height and webCapped/webFloored helpers.
# Lines starting with // are skipped; ratios written by hand
# (MediaQuery.sizeOf(context).width * f) are not detected.
set -euo pipefail

BASELINE=62

cd "$(dirname "$0")/.."

count=$(
  { grep -rhE --include='*.dart' --exclude='web_size_extension.dart' \
      '(dynamic|webCapped|webFloored)(Width|Height)\(' lib |
      grep -vE '^[[:space:]]*//' |
      grep -oE '(dynamic|webCapped|webFloored)(Width|Height)\(' || true; } |
    wc -l | tr -d '[:space:]'
)

if ((count > BASELINE)); then
  echo "Viewport-ratio sizing grew: $count usages, baseline is $BASELINE." >&2
  echo "Use design tokens or LayoutBuilder instead, see CLAUDE.md §6." >&2
  exit 1
fi

if ((count < BASELINE)); then
  echo "Viewport-ratio sizing shrank: $count usages, baseline is $BASELINE." >&2
  echo "Lower BASELINE to $count in scripts/check_dynamic_sizes.sh." >&2
  exit 1
fi

echo "Viewport-ratio sizing: $count usages (baseline $BASELINE)."
