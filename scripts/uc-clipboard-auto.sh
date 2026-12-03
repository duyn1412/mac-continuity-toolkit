#!/bin/zsh
# Auto-check Universal Clipboard every 15 minutes; only repair if a daemon FAILs.
# Never restart sharingd on WARN (e.g. >12h idle remote blob), as restarting sharingd
# disrupts Universal Control and Handoff.
set -euo pipefail

TOOL="$HOME/.local/bin/fix-universal-clipboard"
LOG="$HOME/Library/Logs/uc-clipboard-watchdog.log"

[ -x "$TOOL" ] || exit 0

OUT=$("$TOOL" --check 2>&1 || true)
if echo "$OUT" | grep -qE "^[[:space:]]*FAIL[[:space:]]"; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') daemon failure detected, running repair..." >> "$LOG"
  "$TOOL" >> "$LOG" 2>&1 || true
fi
