# SAKURA NO KEN · 桜の剣

Ink-black glass, dusty sakura pink, jade, muted gold and warm readable text —
the complete Hyprland desktop theme for this machine, kept in one repository.

![Jade Dusk](docs/previews/jade-dusk.jpg)

| Blossom Dawn (dashboard) | Ink Night |
| --- | --- |
| ![Dashboard](docs/previews/dashboard.jpg) | ![Ink Night](docs/previews/ink-night.jpg) |
| **Wofi launcher** | **SwayNC notifications** |
| ![Wofi](docs/previews/launcher.jpg) | ![Notifications](docs/previews/notifications.jpg) |

## What is in the box

| Path | Contents |
| --- | --- |
| `config/hypr/` | Hyprland entry point, visual module, animations, window/layer rules, hyprlock, hypridle, hyprpaper, GPU/monitor config |
| `config/waybar/` | Bar layout and Sakura glass stylesheet |
| `config/wofi/` | Launcher config, two-column pink theme, fuzzy-search helpers |
| `config/swaync/` | Notification centre JSON and stylesheet |
| `config/kitty/`, `config/alacritty/` | Terminal fonts, colours and glass opacity |
| `config/btop/`, `config/fastfetch/` | System monitor and fetch themes |
| `config/fish/`, `config/starship.toml` | Shell prompt and Sakura colour hooks |
| `config/fontconfig/` | Maple Mono NF as the user-wide default family |
| `config/sakura/` | The theme engine: palette, mood renderer, Quickshell panels, scripts, menus, wallpapers, Firefox adapter, docs |
| `config/mozilla/` | Firefox native-messaging manifest and profile fragments |
| `docs/previews/` | Screenshots of the live theme |

Everything is text except the wallpaper, the screenshots and the signed
CaelestiaFox `.xpi`. Machine-specific paths are stored as `@HOME@`; the
installer replaces them with your real `$HOME`.

## Requirements

An Arch-style Hyprland setup with the components already installed:

- `hyprland` (Lua configuration), `hyprlock`, `hypridle`, `hyprpaper`
- `waybar`, `wofi`, `sway-notification-center`
- `kitty` or `alacritty`, `fish`, `starship`, `fastfetch`, `btop`
- `quickshell` (or the runtime bundled in the original Sakura tree) for the
  overview, dashboard, clipboard, OSD and mood panels
- `python` with **Pillow** (`python-pil`) for the mood renderer
- `skwd-wall` for wallpaper management, `cliphist`, `hyprshot`, `playerctl`,
  `pipewire`/`wireplumber`, `brightnessctl`, `blueman`
- Fonts: **Maple Mono NF** (plus a Nerd Font for btop), GTK icon theme
  **McMojave-circle / MacTahoe** (falls back gracefully), cursor **Adwaita**

Optional helpers compiled by `./install.sh --build`: GTK3 settings module,
Thunar glass module and the Qt6 menu style.

## Install

```bash
git clone <this-repo> ~/Documents/GitHub/hyprland_dots
cd ~/Documents/GitHub/hyprland_dots
./install.sh --dry-run     # see every target first
./install.sh               # copy configs and build the scoped portal overlay
```

The installer:

1. backs up every file it replaces to
   `~/.local/state/sakura-no-ken/backup-<timestamp>/`;
2. copies the repo tree into `~/.config/` and
   `~/.local/share/applications/btop.desktop`;
3. substitutes `@HOME@` with your home directory;
4. creates `~/.config/sakura/session/`, a scoped `XDG_CONFIG_HOME` that links
   back to your real configs, so themed apps see the Sakura GTK/Qt palette
   without changing unrelated applications;
5. seeds `~/.config/sakura/state/settings.json` only when it does not exist.

Then log out and back in, or reload:

```bash
hyprctl reload
pkill -x waybar; pkill -x swaync    # your session manager will restart them
~/.config/sakura/bin/reload         # validated Hyprland + bar reload helper
```

Runtime directories from the original installation — `state/`, `session/`,
`logs/`, `previews/`, `runtime/`, compiled `lib/*.so` — are intentionally not
tracked. Existing state, logs and the bundled Quickshell runtime are never
deleted by the installer. On a fresh machine, install `quickshell` from your
package manager, or place the original runtime back under
`~/.config/sakura/runtime/arch/usr/`.

## Firefox

Firefox follows the same three moods live through the signed
**CaelestiaFox 2.0** extension and a small native host:

```bash
./install.sh --firefox
```

That adds the `userChrome.css` import, sets
`toolkit.legacyUserProfileCustomizations.stylesheets`, links `sakura.css` into
the detected release profile and installs the native-messaging manifest (plus
the legacy `~/.mozilla` compatibility link). Then install the bundled add-on
from `~/.config/sakura/firefox/vendor/caelestiafox-2.0.xpi` via
`about:addons` and restart Firefox.

The full browser notes, recovery steps and upstream attribution are in
`config/sakura/firefox/README.md`.

## Desktop moods

Press **Super + Alt + M**, right-click the Waybar date, or open
Dashboard → Moods.

| Mood | Character |
| --- | --- |
| **Blossom Dawn** | cream surfaces, rose ink, daylight glass |
| **Jade Dusk** | charcoal ink with sakura pink, jade and plum |
| **Ink Night** | deeper ink with dusty rose accents |

Moods update Waybar, Wofi, SwayNC, GTK/Qt menu colours, window borders,
terminals, hyprlock and Firefox. Changing a mood writes only generated state;
your keybindings, icons, wallpaper and Firefox preferences stay untouched.

```bash
python3 ~/.config/sakura/moods/mood.py apply jade-dusk
python3 ~/.config/sakura/moods/mood.py apply blossom-dawn
python3 ~/.config/sakura/moods/mood.py apply ink-night
```

## Key bindings

| Keys | Action |
| --- | --- |
| `Super + R` / `Super + Space` | Wofi application launcher |
| `Super + Tab` | live workspace overview |
| `Super + D` | Sanctuary dashboard |
| `Super + Alt + V` | clipboard history |
| `Super + Alt + M` | mood selector |
| `Super + W` | skwd wallpaper picker |
| `Super + L` | lock (refreshes the lock wallpaper first) |
| `Super + N` | notification centre |
| `Super + E` | Thunar through the theme wrapper |
| `Super + Q` / `Super + C` / `Super + M` | terminal / close window / exit Hyprland |

Volume, microphone and brightness keys show matching OSD pills from the
Quickshell panel. More detail lives in `config/sakura/FEATURES.md`.

## How it fits together

- `hypr/hyprland.lua` is the entry point. It imports `colors.lua`, then the
  HyprMod-generated `hyprland-gui.lua`, then the last-loaded `sakura.lua`.
- `sakura.lua` defines the acrylic blur, animation curves, borders and
  per-application opacity rules, then requires `sakura-shell.lua` for the
  panel keybindings.
- `sakura/bin/run` is the only launcher that receives the scoped GTK/Qt
  environment. Normal application launches keep their own colours.
- `sakura/moods/mood.py` renders every participating stylesheet from the
  templates in `sakura/moods/templates/`. Do not hand-edit generated files if
  you want mood switches to keep working; edit the templates instead.
- `sakura/bin/validate` runs the static checks; `sakura/bin/reload` verifies
  the Lua config before asking Hyprland to reload.

## Rebuilding optional pieces

```bash
~/.config/sakura/bin/build-gtk-settings
~/.config/sakura/bin/build-thunar-theme
~/.config/sakura/bin/build-menu-style
```

These need a C compiler and the GTK3/Qt6 development packages. Without them
the wrapper simply skips the matching module.

## Updating from the live desktop

Edit the active files under `~/.config` as usual, then copy the changed files
back into `config/` (replacing `$HOME` with `@HOME@`) and commit. The repository
is the archive; the installer is the path back out.

## Credits

- Theme, layout, scripts and wallpaper prompt: **Sakura No Ken** (this repo).
- [CaelestiaFox](https://github.com/caelestia-dots/caelestia/tree/main/firefox)
  by Soramane — GPL-3.0-only, shipped unmodified in `vendor/`.
- [Quickshell](https://quickshell.org/), [Hyprland](https://hypr.land/),
  [Waybar](https://github.com/Alexays/Waybar),
  [Wofi](https://hg.sr.ht/~scoopta/wofi),
  [SwayNotificationCenter](https://github.com/ErikReider/SwayNotificationCenter),
  [skwd-wall](https://github.com/liixini/skwd-wall) and the Arch Linux packages
  that make the desktop work.

Personal dotfiles are archived as-is; third-party files keep their upstream
licences. The wallpaper in `config/sakura/wallpapers/` was generated for this
theme; its prompt is stored next to it.
