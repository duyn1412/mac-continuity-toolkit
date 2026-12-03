#!/bin/zsh
# Auto-check Universal Clipboard every 15 minutes; only repair if WARN or FAIL is found.
set -euo pipefail

TOOL="$HOME/.local/bin/fix-universal-clipboard"
LOG="$HOME/Library/Logs/uc-clipboard-watchdog.log"

[ -x "$TOOL" ] || exit 0

OUT=$("$TOOL" --check 2>&1 || true)
if echo "$OUT" | grep -qE "^[[:space:]]*(WARN|FAIL)[[:space:]]"; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') issue detected, running repair..." >> "$LOG"
  "$TOOL" >> "$LOG" 2>&1 || true
fi
