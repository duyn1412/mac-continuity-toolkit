#!/bin/bash
# Installs uc-watchdog, fix-universal-clipboard, clipboard auto-watchdog, and fix-uc.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
VENDOR_DIR="$HOME/.local/share/mac-continuity-toolkit"
BIN_DIR="$HOME/.local/bin"
AGENTS_DIR="$HOME/Library/LaunchAgents"
LOGS_DIR="$HOME/Library/Logs"

REMOTE_HOST="${1:-}"

mkdir -p "$VENDOR_DIR" "$BIN_DIR" "$AGENTS_DIR" "$LOGS_DIR"

echo "=== 1. Installing apple-universal-control-fix (uc-watchdog) ==="
if [ -d "$VENDOR_DIR/apple-universal-control-fix/.git" ]; then
  git -C "$VENDOR_DIR/apple-universal-control-fix" pull --ff-only
else
  git clone https://github.com/diegonzn/apple-universal-control-fix.git "$VENDOR_DIR/apple-universal-control-fix"
fi
"$VENDOR_DIR/apple-universal-control-fix/install.sh"

echo "=== 2. Installing fix-universal-clipboard ==="
if [ -d "$VENDOR_DIR/fix-universal-clipboard/.git" ]; then
  git -C "$VENDOR_DIR/fix-universal-clipboard" pull --ff-only
else
  git clone https://github.com/cdamken/fix-universal-clipboard.git "$VENDOR_DIR/fix-universal-clipboard"
fi
ln -sf "$VENDOR_DIR/fix-universal-clipboard/fix-universal-clipboard.sh" "$BIN_DIR/fix-universal-clipboard"

echo "=== 3. Installing fix-uc and uc-clipboard-watchdog ==="
install -m 755 "$DIR/scripts/fix-uc" "$BIN_DIR/fix-uc"
install -m 755 "$DIR/scripts/uc-clipboard-auto.sh" "$BIN_DIR/uc-clipboard-auto.sh"

CLIP_PLIST="$AGENTS_DIR/local.uc-clipboard-watchdog.plist"
sed "s|__HOME__|$HOME|g" "$DIR/launchd/local.uc-clipboard-watchdog.plist" > "$CLIP_PLIST"
launchctl bootout "gui/$(id -u)/local.uc-clipboard-watchdog" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$CLIP_PLIST"

echo "[OK] Local Mac setup complete."
echo "     Make sure $BIN_DIR is in your PATH."

if [ -n "$REMOTE_HOST" ]; then
  echo "=== 4. Installing on remote Mac ($REMOTE_HOST) ==="
  ssh "$REMOTE_HOST" 'rm -rf ~/mac-continuity-toolkit'
  scp -r "$DIR" "$REMOTE_HOST:~/mac-continuity-toolkit"
  ssh "$REMOTE_HOST" 'cd ~/mac-continuity-toolkit && ./install.sh'
fi
