#!/bin/bash
# Uninstalls mac-continuity-toolkit LaunchAgents and scripts.
set -euo pipefail

VENDOR_DIR="$HOME/.local/share/mac-continuity-toolkit"
BIN_DIR="$HOME/.local/bin"
AGENTS_DIR="$HOME/Library/LaunchAgents"

launchctl bootout "gui/$(id -u)/local.uc-clipboard-watchdog" 2>/dev/null || true
rm -f "$AGENTS_DIR/local.uc-clipboard-watchdog.plist"
rm -f "$BIN_DIR/uc-clipboard-auto.sh" "$BIN_DIR/fix-uc" "$BIN_DIR/fix-universal-clipboard"

if [ -x "$VENDOR_DIR/apple-universal-control-fix/uninstall.sh" ]; then
  "$VENDOR_DIR/apple-universal-control-fix/uninstall.sh"
fi

rm -rf "$VENDOR_DIR"
echo "[OK] Uninstalled mac-continuity-toolkit."
