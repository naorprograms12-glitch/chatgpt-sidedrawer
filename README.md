# ChatGPT Side Drawer for JaKooLit / Hyprland

A small Hyprland productivity feature that opens ChatGPT as a Chrome app window and toggles it like a side drawer.

## Preview

TODO: Add screenshot/GIF.

## Behavior

`SUPER + Z`

- If ChatGPT drawer is not running: open it and show it.
- If hidden: show it centered on the focused monitor.
- If visible: hide it into a special hidden workspace.

## Requirements

- Ubuntu
- JaKooLit Hyprland-Dots
- Hyprland / hyprctl
- jq
- Google Chrome or Chromium

## Install

```bash
git clone https://github.com/naorprograms12-glitch/chatgpt-sidedrawer.git
cd chatgpt-sidedrawer
./install.sh
```

## One-Line Install

```bash
tmp="$(mktemp -d)" && git clone --depth 1 https://github.com/naorprograms12-glitch/chatgpt-sidedrawer.git "$tmp" && bash "$tmp/install.sh"
```

If you fork this repo, replace `naorprograms12-glitch` with your own GitHub username.

## Uninstall

```bash
./uninstall.sh
```

## Installed Paths

- Script: `~/.local/bin/chatgpt-sidedrawer`
- Keybind config: `~/.config/hypr/UserConfigs/UserKeybinds.conf`
- Chrome profile: `~/.local/share/chrome-chatgpt-drawer`
- Cache/state: `~/.cache/hypr-drawer`

## Privacy

Do not commit the Chrome profile. It may contain login cookies/session data.

## Customization

You can adjust the default behavior in `bin/chatgpt-sidedrawer`:

```bash
URL="https://chatgpt.com"
SIDE_MARGIN=90
TOP_MARGIN=55
BOTTOM_MARGIN=45
```

- `URL` controls which web app opens in Chrome app mode.
- `SIDE_MARGIN` sets the left and right visible margin.
- `TOP_MARGIN` sets the top offset from the focused monitor.
- `BOTTOM_MARGIN` sets the bottom gap used when calculating window height.

## Troubleshooting

Check that required commands are available:

```bash
command -v hyprctl
command -v jq
command -v google-chrome
hyprctl clients -j | jq '.[] | {class, initialClass, title, floating, workspace}'
```

If `google-chrome` is not installed, `google-chrome-stable`, `chromium`, or `chromium-browser` are also supported by the installer and runtime script.

## Keybind Conflicts

The installer does not add `SUPER + Z` if it detects an existing active binding. Commented lines are ignored during conflict detection, and you can add the bind manually to a different free key if needed.
