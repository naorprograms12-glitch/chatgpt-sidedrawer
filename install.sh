#!/usr/bin/env bash
set -euo pipefail

APP_NAME="chatgpt-sidedrawer"
DEFAULT_HOTKEY_MOD="SUPER"
DEFAULT_HOTKEY_KEY="Z"

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_BIN="$REPO_DIR/bin/$APP_NAME"

INSTALL_DIR="$HOME/.local/bin"
INSTALL_BIN="$INSTALL_DIR/$APP_NAME"

HYPR_DIR="$HOME/.config/hypr"
HYPR_CONFIGS_DIR="$HYPR_DIR/configs"
HYPR_USER_CONFIGS_DIR="$HYPR_DIR/UserConfigs"
HYPR_USER_KEYBINDS="$HYPR_USER_CONFIGS_DIR/UserKeybinds.conf"

PROFILE_DIR="$HOME/.local/share/chrome-chatgpt-drawer"
CACHE_DIR="$HOME/.cache/hypr-drawer"

missing=()

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || missing+=("$1")
}

has_chrome() {
  command -v google-chrome >/dev/null 2>&1 ||
  command -v google-chrome-stable >/dev/null 2>&1 ||
  command -v chromium >/dev/null 2>&1 ||
  command -v chromium-browser >/dev/null 2>&1
}

echo "Checking dependencies..."

need_cmd hyprctl
need_cmd jq

if ! has_chrome; then
  missing+=("google-chrome or chromium")
fi

if [[ ! -d "$HYPR_DIR" ]]; then
  missing+=("Hyprland config directory: ~/.config/hypr")
fi

if [[ ! -d "$HYPR_USER_CONFIGS_DIR" ]]; then
  missing+=("JaKooLit UserConfigs directory: ~/.config/hypr/UserConfigs")
fi

if [[ ! -f "$SOURCE_BIN" ]]; then
  missing+=("repo file: bin/$APP_NAME")
fi

if (( ${#missing[@]} > 0 )); then
  echo
  echo "Missing dependencies / required paths:"
  for item in "${missing[@]}"; do
    echo "- $item"
  done

  echo
  echo "Possible fixes:"
  echo "sudo apt install jq"
  echo "Install Google Chrome or Chromium."
  echo "Make sure JaKooLit / Hyprland-Dots is installed first."
  exit 1
fi

echo "Installing $APP_NAME..."

mkdir -p "$INSTALL_DIR"
mkdir -p "$CACHE_DIR"
mkdir -p "$PROFILE_DIR"
mkdir -p "$HYPR_USER_CONFIGS_DIR"

install -m 755 "$SOURCE_BIN" "$INSTALL_BIN"

touch "$HYPR_USER_KEYBINDS"

timestamp="$(date +%Y%m%d-%H%M%S)"
cp "$HYPR_USER_KEYBINDS" "$HYPR_USER_KEYBINDS.bak-$APP_NAME-$timestamp"

active_super_z_conflicts="$(
  grep -RniE '^[[:space:]]*bind[^#]*=[[:space:]]*(\$mainMod|SUPER)[[:space:]]*,[[:space:]]*Z[[:space:]],|^[[:space:]]*bind[^#]*=[[:space:]]*(\$mainMod|SUPER)[[:space:]]*,[[:space:]]*Z[[:space:]]*,' \
    "$HYPR_CONFIGS_DIR" "$HYPR_USER_CONFIGS_DIR" 2>/dev/null \
    | grep -v "$APP_NAME" || true
)"

if grep -q "$APP_NAME" "$HYPR_USER_KEYBINDS"; then
  echo "Keybind already exists in:"
  echo "$HYPR_USER_KEYBINDS"
elif [[ -n "$active_super_z_conflicts" ]]; then
  echo
  echo "Installed script, but did NOT add the keybind automatically."
  echo
  echo "Reason: SUPER + Z appears to already be bound here:"
  echo "$active_super_z_conflicts"
  echo
  echo "Add this manually to another free keybind in:"
  echo "$HYPR_USER_KEYBINDS"
  echo
  echo "Suggested line:"
  echo "bind = SUPER, Z, exec, ~/.local/bin/$APP_NAME"
else
  cat >> "$HYPR_USER_KEYBINDS" <<EOF

# ChatGPT side drawer
bind = SUPER, Z, exec, ~/.local/bin/$APP_NAME
EOF

  echo "Added keybind:"
  echo "SUPER + Z -> $INSTALL_BIN"
fi

hyprctl reload >/dev/null 2>&1 || true

echo
echo "Installed successfully."
echo
echo "Script installed at:"
echo "$INSTALL_BIN"
echo
echo "Use SUPER + Z to toggle ChatGPT side drawer if the keybind was added."
echo
echo "Chrome profile path:"
echo "$PROFILE_DIR"
echo
echo "Temporary state path:"
echo "$CACHE_DIR"
echo
echo "Note: the Chrome profile and cache are intentionally local and are not part of this repo."

