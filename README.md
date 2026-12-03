# mac-continuity-toolkit

An all-in-one toolkit to **automatically keep Apple Universal Control and Universal Clipboard stable**, and **instantly recover AirDrop / AWDL (`awdl0`)** between Macs without rebooting — especially useful when pairing a modern Apple Silicon Mac with an older Intel Mac running OpenCore Legacy Patcher (OCLP).

## Tested Hardware & Environment

Verified working on the following pair:

- **Primary Mac:** MacBook Pro (`Mac14,7`, Apple M2) — **macOS 27.2.1**
- **Secondary Mac:** iMac (`iMac14,2`, Quad-Core Intel Core i7, Late 2013) — **macOS 15.5** (OpenCore Legacy Patcher)

## What's Included

1. **[`diegonzn/apple-universal-control-fix`](https://github.com/diegonzn/apple-universal-control-fix) (`uc-watchdog`)**
   - Background `LaunchAgent` that streams `UniversalControl` logs with minimal CPU overhead.
   - Automatically restarts `rapportd`, `sharingd`, and `UniversalControl` when a link drops, stalls in a link storm, or exceeds memory limits.
2. **[`cdamken/fix-universal-clipboard`](https://github.com/cdamken/fix-universal-clipboard)**
   - Diagnostics (`--check`) and repair for Universal Clipboard when copy/paste silently stops working between devices, while preserving your current text clipboard.
3. **`local.uc-clipboard-watchdog` (`scripts/uc-clipboard-auto.sh`)**
   - `LaunchAgent` running every 15 minutes (`900s`) that executes `fix-universal-clipboard --check`.
   - Triggers a repair **only** when `WARN` or `FAIL` is detected, so active copy/paste is never interrupted.
4. **`fix-uc` (`scripts/fix-uc`)**
   - One-command emergency recovery when two Macs **cannot discover or connect to each other at all** (e.g., AirDrop fails one-way, or `UniversalControl` logs `RPErrorDomain -71143` / `kNetworkErr`).
   - Resets `awdl0`, `airportd`, `rapportd`, `sharingd`, `UniversalControl`, and `fix-universal-clipboard` on the local Mac and optionally on the remote Mac over SSH — **no reboot required**.
   - **Network impact:** Requires `sudo` and restarts `airportd`, which **briefly disconnects Wi-Fi for ~3–5 seconds** before automatically reconnecting. Avoid running it during active calls or large downloads.

## Installation

> **Prerequisite for remote Mac (`SSH`)**: If you want to install or run `fix-uc` against a second Mac (e.g., an iMac) from your primary Mac, enable **Remote Login (SSH)** on the second Mac under **System Settings > General > Sharing > Remote Login** (SSH key authentication recommended). Otherwise, run `./install.sh` and `fix-uc local` directly on each Mac.

```bash
git clone https://github.com/duyn1412/mac-continuity-toolkit.git
cd mac-continuity-toolkit
./install.sh
```

To install on both your local Mac and a second Mac over SSH at the same time:

```bash
./install.sh user@other-mac.local
```

Make sure `~/.local/bin` is in your `PATH` (add to `~/.zshrc` if needed):

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Usage

- Check Universal Clipboard health:
  ```bash
  fix-universal-clipboard --check
  ```
- Recover wedged AWDL / Universal Control / AirDrop without rebooting:
  ```bash
  fix-uc                                      # smart mode: reset remote first, only reset local AWDL if needed
  fix-uc both                                 # force reset AWDL on both Macs
  fix-uc local                                # reset local Mac only
  UC_IMAC_HOST=user@other-mac.local fix-uc    # smart mode with remote Mac via SSH
  ```
- View logs:
  ```bash
  tail -f ~/Library/Logs/uc-watchdog.log
  tail -f ~/Library/Logs/uc-clipboard-watchdog.log
  ```

## Real-World Troubleshooting Notes

- **AirDrop works A → B, but B → A cannot see or send:**
  1. Check **System Settings > Network > Firewall > Options...** on the receiving Mac — **Stealth Mode** can block incoming AWDL probes.
  2. If `awdl0` / `airportd` is wedged (common after long uptime or on OCLP Wi-Fi), run `fix-uc` on both Macs to reset `awdl0` and `airportd` without rebooting.
- **Install on both Macs:** Running `uc-watchdog` and `uc-clipboard-watchdog` on both machines ensures recovery from either side.

## Uninstall

```bash
./uninstall.sh
```
