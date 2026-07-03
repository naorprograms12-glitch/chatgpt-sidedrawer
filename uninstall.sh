#!/usr/bin/env bash
set -euo pipefail

APP_NAME="chatgpt-sidedrawer"
INSTALL_BIN="$HOME/.local/bin/$APP_NAME"

HYPR_USER_KEYBINDS="$HOME/.config/hypr/UserConfigs/UserKeybinds.conf"
PROFILE_DIR="$HOME/.local/share/chrome-chatgpt-drawer"
CACHE_DIR="$HOME/.cache/hypr-drawer"

echo "Uninstalling $APP_NAME..."

rm -f "$INSTALL_BIN"

if [[ -f "$HYPR_USER_KEYBINDS" ]]; then
  timestamp="$(date +%Y%m%d-%H%M%S)"
  cp "$HYPR_USER_KEYBINDS" "$HYPR_USER_KEYBINDS.bak-$APP_NAME-uninstall-$timestamp"

  # Remove the comment line and the keybind line.
  sed -i '\|# ChatGPT side drawer|d' "$HYPR_USER_KEYBINDS"
  sed -i '\|chatgpt-sidedrawer|d' "$HYPR_USER_KEYBINDS"
fi

hyprctl reload >/dev/null 2>&1 || true

echo
echo "Removed:"
echo "$INSTALL_BIN"
echo
echo "Hyprland keybind removed if it existed."
echo
echo "Chrome profile was NOT deleted:"
echo "$PROFILE_DIR"
echo
echo "Cache/state was NOT deleted:"
echo "$CACHE_DIR"
echo
echo "To delete them manually, run:"
echo "rm -rf \"$PROFILE_DIR\" \"$CACHE_DIR\""

