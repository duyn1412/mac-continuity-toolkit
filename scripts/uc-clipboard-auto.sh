#!/bin/zsh
# Auto-check Universal Clipboard every 15 minutes; only repair if a daemon FAILs.
# Never restart sharingd on WARN (e.g. >12h idle remote blob), as restarting sharingd
# disrupts Universal Control and Handoff.
set -euo pipefail

TOOL="$HOME/.local/bin/fix-universal-clipboard"
LOG="$HOME/Library/Logs/uc-clipboard-watchdog.log"

[ -x "$TOOL" ] || exit 0

OUT=$("$TOOL" --check 2>&1 || true)
TS=$(date '+%Y-%m-%d %H:%M:%S')

if echo "$OUT" | grep -qE "^[[:space:]]*FAIL[[:space:]]"; then
  echo "$TS check: FAIL detected, running repair..." >> "$LOG"
  "$TOOL" >> "$LOG" 2>&1 || true
elif echo "$OUT" | grep -qE "^[[:space:]]*WARN[[:space:]]"; then
  echo "$TS check: WARN (ignored, no repair)" >> "$LOG"
else
  echo "$TS check: OK" >> "$LOG"
fi
