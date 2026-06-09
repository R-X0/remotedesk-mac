#!/usr/bin/env bash
#
# RemoteDesk — macOS one-line installer.
#
#   curl -fsSL https://<control-plane>/install.sh | RD_CODE=123456 bash
#   curl -fsSL https://<control-plane>/install.sh | RD_TOKEN=<download-token> bash
#
# It installs ffmpeg (if missing), drops RemoteDesk.app into ~/Applications, and
# runs `setup` — which enrolls, prompts for Screen Recording + Accessibility, and
# installs the background LaunchAgent. One command, fully self-configuring.
#
# Env knobs (all optional except a code/token):
#   RD_SERVER        control-plane base URL   (default baked below)
#   RD_CODE          one-time pairing code    (from the dashboard)
#   RD_TOKEN         download token           (alternative to RD_CODE)
#   RD_DOWNLOAD_URL  override the .app zip URL (default: $RD_SERVER/download/agent/macos)
set -euo pipefail

RD_SERVER="${RD_SERVER:-https://control-plane-production-3fa7.up.railway.app}"
RD_DOWNLOAD_URL="${RD_DOWNLOAD_URL:-https://github.com/R-X0/remotedesk-mac/releases/latest/download/RemoteDesk-app.zip}"
APP_DIR="${HOME}/Applications/RemoteDesk.app"
BIN="${APP_DIR}/Contents/MacOS/RemoteDesk"

say() { printf '\033[1;36m▸\033[0m %s\n' "$1"; }
die() { printf '\033[1;31m✗ %s\033[0m\n' "$1" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "This installer is for macOS."

# 1. ffmpeg (capture backend) ------------------------------------------------
if ! command -v ffmpeg >/dev/null 2>&1 \
   && [ ! -x /opt/homebrew/bin/ffmpeg ] && [ ! -x /usr/local/bin/ffmpeg ]; then
  if command -v brew >/dev/null 2>&1; then
    say "Installing ffmpeg via Homebrew…"
    brew install ffmpeg
  else
    die "ffmpeg not found and Homebrew is not installed. Install Homebrew (https://brew.sh) then re-run, or 'brew install ffmpeg' first."
  fi
fi

# 2. download + unpack RemoteDesk.app ----------------------------------------
say "Downloading RemoteDesk…"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
curl -fSL "$RD_DOWNLOAD_URL" -o "$TMP/RemoteDesk-app.zip" || die "download failed from $RD_DOWNLOAD_URL"

say "Installing to ~/Applications…"
rm -rf "$APP_DIR"
mkdir -p "${HOME}/Applications"
ditto -x -k "$TMP/RemoteDesk-app.zip" "${HOME}/Applications" 2>/dev/null \
  || unzip -oq "$TMP/RemoteDesk-app.zip" -d "${HOME}/Applications"
[ -x "$BIN" ] || die "unexpected bundle layout (missing $BIN)"
# Clear the quarantine flag so it launches without a Gatekeeper prompt.
xattr -dr com.apple.quarantine "$APP_DIR" 2>/dev/null || true

# 3. self-configure (enroll + permissions + LaunchAgent) ---------------------
say "Configuring…"
if [ -n "${RD_TOKEN:-}" ]; then
  "$BIN" setup --server "$RD_SERVER" --token "$RD_TOKEN"
elif [ -n "${RD_CODE:-}" ]; then
  "$BIN" setup --server "$RD_SERVER" --code "$RD_CODE"
else
  "$BIN" setup --server "$RD_SERVER" || true
  printf '\033[1;33m⚠ No RD_CODE/RD_TOKEN given — enroll manually:\033[0m\n  %s setup --server %s --code <PAIRING_CODE>\n' "$BIN" "$RD_SERVER"
fi

printf '\033[1;32m✓ RemoteDesk installed.\033[0m If prompted, enable RemoteDesk under BOTH\n'
printf '  Screen Recording and Accessibility (System Settings ▸ Privacy & Security),\n'
printf '  then it appears in your dashboard. Re-check anytime: %s doctor\n' "$BIN"
