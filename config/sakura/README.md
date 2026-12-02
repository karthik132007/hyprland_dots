# SAKURA NO KEN · 桜の剣

Applied on 31 October 2026 to the existing Arch Linux / Hyprland desktop.

The design uses ink-black glass, dusty sakura pink, jade, muted gold, warm readable text,
and a cinematic Japanese landscape. It retains the installed desktop components.
No packages were installed or removed, and no boot, driver or system service settings
were changed.

## Where things live

| Component | Active configuration |
| --- | --- |
| Hyprland entry point | `~/.config/hypr/hyprland.lua` |
| Visual override | `~/.config/hypr/sakura.lua`, loaded after `hyprland-gui.lua` |
| Waybar | `~/.config/waybar/config`, `style.css` |
| Wofi | `~/.config/wofi/config`, `style.css` |
| SwayNC | `~/.config/swaync/config.json`, `style.css` |
| Hyprlock | `~/.config/hypr/hyprlock.conf` |
| Hypridle | `~/.config/hypr/hypridle.conf`; automatic idle actions remain disabled |
| Kitty | Existing config plus the final `../sakura/kitty.conf` include |
| Alacritty | `~/.config/alacritty/alacritty.toml` |
| Fish prompt | Existing config sources `sakura/fish.fish` only in Hyprland |
| Starship | `~/.config/sakura/starship.toml` |
| GTK / Qt application overlay | `~/.config/sakura/session/` |
| Design palette | `~/.config/sakura/palette.json` |
| Wallpaper original | `~/.config/sakura/wallpapers/sakura-no-ken.png` |
| Wallpaper in skwd library | `~/Pictures/Wallpapers/sakura-no-ken.png` |
| Validation and runtime logs | `~/.config/sakura/logs/` |
| Actual screenshots | `~/.config/sakura/previews/` |

The component sources are also retained under `sakura/` for reference. The active
Waybar/Wofi/SwayNC files are ordinary files, so edit their active locations to make
changes. The compositor visual module, terminal include and scoped toolkit styles
are consumed directly.

## Behavior and controls

All existing keybinding keys, display modes, display routing, input devices, media
controls, screenshot bindings, clipboard watchers, authentication agents and startup
applications were retained except the obsolete wallpaper startup commands described
below. Odd/even workspace routing to the internal/HDMI displays remains in place.
Laptop workspace outer gaps are now 10px. Windows use 2px borders and 16px rounding.

- Super+R / Super+Space: application launcher, with the existing fuzzy search.
- Super+W: the existing native skwd wallpaper selector.
- Super+L: lock, updating the lock background from skwd first.
- Super+N: notification center. Existing notification management bindings remain.
- Waybar's left side: workspaces and always-visible CPU, memory, temperature and disk
  statistics; click a statistic to open btop. Brightness, Bluetooth, tray, audio and
  networking are directly accessible on the right. The center clock is unchanged.
- Waybar's wallpaper icon: open skwd; right-click to return to the sanctuary wallpaper.
- Waybar's lock: lock immediately; right-click for a session menu. Log out, restart
  and power off require a second selection. Existing Super+M still exits Hyprland.

The original `hyprland.lua` was read in full. It is a native Lua configuration for
the installed Hyprland 0.57.0, not a third-party Lua loader. It imports `colors.lua`
and the HyprMod-generated `hyprland-gui.lua`. Those two files remain unchanged. The
new visual module deliberately loads last so GUI-generated gaps and tearing choices
cannot silently defeat the theme. Monitor and input definitions stay in the entry file.

The old `hyprpaper` startup was removed because skwd already has its own renderer;
two redundant live Hyprpaper instances were stopped. The nonexistent legacy
`~/skwd-wall/daemon.qml` startup was replaced by an idempotent native skwd daemon
check. No new wallpaper manager or polling daemon was added.

The lock helper reads skwd's selected connected static wallpaper at lock time. PNG,
JPEG and WebP selections are supported; animated wallpapers and an unavailable daemon
fall back to the sanctuary artwork. The pink/gold UI palette stays fixed when skwd
regenerates legacy color files. Kitty applies its Sakura include last for this reason.

## Toolkit scope

The launcher, file-manager binding and themed controls use `sakura/bin/run`.
It supplies a separate GTK/Qt config directory. Existing unrelated app configuration
entries in that directory are symlinks to their original locations. Color and icon preferences remain separate from the latest Maple Mono font defaults.
Global GTK, Qt, KDE and dconf font preferences now use Maple Mono as requested.

GTK3 portal settings otherwise override settings.ini, so a small process-local GTK3
module sets the font, the original MacTahoe icons and Adwaita cursor through GtkSettings. Its
source is `gtk3-settings.c`; rebuild it with `sakura/bin/build-gtk-settings` after
moving to a different architecture. It uses the already installed C compiler and GTK3
development files. GTK4/libadwaita receive the scoped palette and font CSS; individual
GTK4 apps retain the original MacTahoe icon choice provided by the desktop portal. Qt6 uses the installed qt6ct plugin
and a custom Fusion palette. A Qt5 palette config is prepared, but qt5ct is not installed
and Qt5-specific rendering was not verified.

Applications that already have a running single-instance process may need to be closed
and relaunched to pick up the toolkit theme. Applications first configured through
the wrapper can create new config entries under `sakura/session/`; existing entries
continue to use their linked original locations. Ordinary launches from another desktop
session retain its colors and icons; Maple Mono font defaults apply throughout the account. Kitty and Alacritty use their shared
terminal configs; Fish's prompt change is gated to Hyprland.

## Validation

Run static checks and a safe component reload with:

```bash
~/.config/sakura/bin/validate
~/.config/sakura/bin/reload
```

Completed checks:

- Installed Hyprland 0.57.0 native `--verify-config` accepted the complete configuration.
- Every Hypr Lua file passed `luac -p`; live `hyprctl configerrors` was empty.
- Waybar JSON, Alacritty/Starship TOML and the installed SwayNC 0.12.6 JSON schema passed.
- Installed GTK3 and GTK4 CSS parsers accepted all theme styles.
- Bash and Fish syntax checks passed; Starship rendered its actual prompt.
- Wofi searched installed desktop entries and opened Kitty in a separate compositor.
- Hyprlock 0.9.6 rendered and acquired the separate compositor's session lock without
  config errors. The real desktop was never locked by testing. No password was submitted.
- skwd switched from the new wallpaper to the old one and back; lock-background
  synchronization followed both selections. The library contains the new wallpaper.
- Live Waybar and SwayNC ran and their actual layers and rendered views were inspected.
- Scoped GTK3 settings now return Maple Mono NF 10, MacTahoe and Adwaita. GTK4 also reported
  MacTahoe. A real Qt6
  QApplication returned Window `#1c1b22`, Highlight `#f2a7b5`, HighlightedText `#101014`
  and Papirus-Dark icons.
- Original backup file hashes remained intact. The actual restoration script was tested
  against a temporary target: every original file hash matched and new files were rescued.

The connected 1920×1080 internal panel was inspected. The disconnected HDMI display,
real password authentication, physical hardware control actions, suspend, reboot and
logout were not exercised. No idle-lock preference was changed. Some tray-library GTK
accelerator warnings remain in Waybar's startup log; the bar stays running and no
configuration parser errors were reported.

SwayNC can be started first by its installed D-Bus/systemd user service, which reads
the same active JSON/CSS. A later duplicate launch exits with "already running".
The final live session has one SwayNC instance; later arriving notifications were
preserved rather than forcing another restart just to change its environment.

## Restore the previous desktop

The complete timestamped backup is:

`~/.config/hyprland-backups/pre-sakura-20261031-205238/`

It contains the original configuration trees with permissions, path/hash manifest,
installed package/version list, Hyprland version, original skwd output selection,
skwd look export and a consistent SQLite snapshot. Never delete this backup.

Run:

```bash
bash ~/.config/hyprland-backups/pre-sakura-20261031-205238/restore.sh
```

After the confirmation, the script restores the previous wallpaper through skwd,
moves the current themed configuration and the unchanged added library wallpaper to a
new `before-restore-*` rescue folder inside the backup, then copies the originals back.
It deletes no personal files and does not overwrite the original backup. An added
wallpaper that you have edited since installation is retained in place. The skwd
database snapshot is retained for emergency recovery; normal restore keeps subsequent
library metadata and history intact.

Log out and back in after restoration so both old startup programs and toolkit
environments are recreated. For a partial live return, run `hyprctl reload`, restart
Waybar/SwayNC, and start Hyprpaper if you want its original competing setup as well.
Do not run the Sakura reload helper after restoring, since that helper is rescued too.

## Reference documentation

- [Hyprland configuration API](https://wiki.hypr.land/configuring/core/config-options/)
- [Lua transition and native configuration discovery](https://hypr.land/news/26_lua/)
- [Hyprland dispatchers](https://wiki.hypr.land/configuring/core/dispatchers/)
- [hyprctl Lua command syntax](https://wiki.hypr.land/configuring/core/advanced-configuration/using-hyprctl/)
- [Animations](https://wiki.hypr.land/configuring/core/animations/)
- [Layer rules](https://wiki.hypr.land/configuring/core/rules/layer-rules/)
- [Waybar styling](https://github.com/Alexays/Waybar/wiki/Styling)
- [SwayNC upstream](https://github.com/ErikReider/SwayNotificationCenter)
- [Hyprlock 0.9.6 example](https://raw.githubusercontent.com/hyprwm/hyprlock/v0.9.6/assets/example.conf)
- [Installed Wofi configuration manual](https://man.archlinux.org/man/wofi.5.en)
- [skwd upstream](https://github.com/liixini/skwd-wall)

The original wallpaper was created with the built-in imagegen tool; the prompt is
saved in `wallpapers/prompt.txt`. The resulting bitmap is 1672×941 and scales to the
1920×1080 panel. No third-party wallpaper was downloaded.

## Jade and Tahoe refinement

Added jade `#8CCBB5` for connectivity, toggles and focus states, plus jade, plum and
warm-brown surface tones. Waybar's islands, Wofi's search and selection, SwayNC's
quick settings, toolkit surfaces, window borders, lock screen and terminal colors
now use this variation. GTK3/GTK4 keep the original MacTahoe icons; Qt retains
Papirus-Dark. Existing GTK applications may need to be reopened to pick up the icon
change. No icon packages were replaced or global desktop settings changed.

The previous Sakura revision is backed up at
`~/.config/hyprland-backups/pre-jade-tahoe-20261031-210948/`. Its `restore.sh` restores
that revision. The original pre-Sakura backup and restoration instructions above
remain available. The updated CSS, native Lua, toolkit icons and live reload were
verified; GTK3's folder icon resolves to `/usr/share/icons/MacTahoe/places/scalable/folder.svg`.

## Wofi refinement

Wofi uses a flat pink-only interface with two columns and a 2px outer border.
Its earlier jade gradient has been removed. Tahoe app icons and the rest of the desktop
remain as configured. The updated launcher is loaded the next time Wofi opens.

## Maple Mono defaults and aligned Waybar

Waybar uses Maple Mono NF at 13px, 4px between top-level modules, equal 28px action
cells, equal percentage-field widths and consistent vertical padding. The clock
uses the same font and size. The Wi-Fi icon uses the matching Nerd Font family.
The layout was rendered and inspected live at 1920×1080.

Maple Mono NF is the user-wide default for Fontconfig's serif, sans-serif and
monospace aliases, GTK3/GTK4, Qt, KDE, terminal and themed component text. Explicit
application typography can still override a system default; existing applications
may need restarting. Tahoe GTK icons and Wofi's pink two-column layout are retained.

btop has no independent GUI font preference. `sakura/bin/btop` opens it in Kitty
with `font_family=JetBrainsMono Nerd Font`; Waybar's btop actions, the application
launcher use that helper. Typing `btop` in Fish runs the native binary in the current
terminal and inherits its font. The helper also detects terminal callers so cached
versions of the earlier Fish function do not open another window. GUI launches retain
the JetBrains Nerd Font Kitty override. Help/version flags print in the calling terminal.

The full pre-font revision, original desktop font keys and btop desktop entry state
are saved in `~/.config/hyprland-backups/pre-maple-waybar-20261031-212332/`.
Run that backup's `restore.sh` to undo this font/alignment revision. To return all
the way to the desktop before Sakura, run that restoration first, then the original
`pre-sakura-20261031-205238/restore.sh` described above. Neither script deletes the
original backups.

References: [Fontconfig aliases](https://fontconfig.pages.freedesktop.org/fontconfig/fontconfig-user.html)
and [Kitty font configuration](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.font_family).

## Direct controls and restored terminal startup

The hover drawer was removed. Workspaces and CPU/memory/temperature/disk monitors
are visible on the left. The center clock configuration is unchanged; tray, brightness,
Bluetooth and the existing right-side controls are directly accessible.

Wofi keeps its pink two-column design and 2px border, with 520px requested height,
eight rows and 32px app icons. New interactive Fish terminals run the original fastfetch
configuration; the Japanese startup banner was removed. Starship remains the prompt.

Both the normal Fish `btop` command and a simulated cached older function were tested
in a real pseudo-terminal: fastfetch appeared, btop ran there, and no Kitty child was
created. The live bar and taller launcher were inspected.

Backup: `~/.config/hyprland-backups/pre-direct-controls-20261031-213523/`.
Its restoration helper returns to the preceding revision.

## Frosted context menus

Hyprland popup blur is enabled with `decoration.blur.popups = true` and a 0.2 alpha
cutoff so fully transparent rounded corners remain clear. Waybar, Wofi and SwayNC
layers also enable popup blur. Window opacity, fonts, icons and launcher layout
were not changed for this refinement.

GTK3 menus and GTK4 popovers use 80% opaque ink backgrounds, 12px corners and a
subtle pink outline. Their shared styles are in `sakura/menus/gtk3.css` and
`gtk4.css`, imported by both the global and scoped GTK configurations. Waybar's
menu CSS also imports the GTK3 rules. Open applications may need to be relaunched.

Qt6 applications launched through `sakura/bin/run` use the `SakuraGlass` standard
Qt style plugin plus `menus/qt6.qss`. Only QMenu receives an alpha surface; the
parent window remains opaque. The plugin is needed because an RGBA stylesheet
alone left a square background beneath the rounded menu. Rebuild it with
`sakura/bin/build-menu-style` if required after a Qt toolchain change. It uses
the already installed compiler and Qt6 libraries; no package was installed.

Verification: native Hyprland configuration and installed GTK CSS parsers passed.
Live GTK3 menus, including outside the scoped launcher, reported alpha 0.8 and a
32-bit RGBA visual. GTK4 popovers and normal Qt6 popup input were exercised on the
live compositor. Qt6 reported an 8-bit alpha surface, a completely transparent
corner, body alpha 204/255 and an opaque parent. Screenshots over a checkerboard
were inspected for transparency, blur and rounded corners.

Applications that draw their own browser/Electron or web-content menus can retain
application-specific styling. Qt5-specific menu rendering was not changed or
verified. Existing Qt6 processes need reopening to load the new style plugin.

Backup: `~/.config/hyprland-backups/pre-glass-menus-20261031-215438/`.
Its `restore.sh` returns to the preceding revision and retains the current files
in a rescue folder.

References: [Hyprland popup blur](https://wiki.hypr.land/configuring/core/config-options/),
[popup blur for layers](https://wiki.hypr.land/configuring/core/rules/layer-rules/),
[GTK popover nodes](https://docs.gtk.org/gtk4/class.Popover.html),
[Qt style sheets](https://doc.qt.io/qt-6/stylesheet-reference.html).

## Liquid glass ecosystem — 1 November 2026

The installed Hyprland 0.57.0 supports the native `acrylic` blur variant. It is now
selected in `hypr/sakura.lua`: size 8, three passes, refraction 10, edge width 24,
clarity 0.35, very low chromatic separation, and a faint pink optical tint. The
existing popup and layer blur rules remain enabled. This is a compositor effect;
no extra renderer, patched compositor, or background service was installed.

Current glass surfaces:

- Waybar capsules: 66% tinted backgrounds, with no visible border or inset highlight.
  Module placement, date/time, spacing and fonts retain their existing settings.
- Wofi: 76% pink/ink glass, a 2px pink edge, existing 24px outer corners, two
  columns, height 520 and 32px icons. Its surface stays flat rather than using a
  decorative gradient.
- SwayNC: 76% control-center background, 78% popup notification cards, translucent
  controls, and lighter nested cards. GTK 4.24 requires a `backdrop-filter` blur
  request; that is set on the control center, floating notifications and cards.
  CSS was reloaded without restarting SwayNC or clearing personal notifications.
- Kitty and Alacritty: 86% background opacity. Terminal window rules preserve full
  foreground opacity and allow the compositor blur. New Kitty windows use the
  effective Sakura include; its old earlier opacity/blur lines are superseded.
- GTK4 context menus also request backdrop blur explicitly. Existing GTK3/Qt6 menu
  styling continues to use the compositor's popup blur.
- Hyprlock: the existing static wallpaper blur is now size 6 with two passes, and
  the input panel has an 80% fill. Hyprlock renders its own wallpaper blur rather
  than the live acrylic shader. The lock screen was not activated during testing.

The scoped GTK3 settings module now reloads Wofi's own CSS above GTK user-theme
priority in the Wofi process only. Without this, the scoped theme's opaque
`.background` rule obscured the launcher transparency. Rebuild using
`sakura/bin/build-gtk-settings`; the build atomically replaces the module so
existing GTK applications can retain their loaded version safely.

Validation: native Hyprland parsing and live `configerrors` are clean; the running
compositor reports acrylic variant 8, refraction 10, clarity 0.35 and three passes.
GTK3/GTK4 CSS parsing, JSON/TOML/schema, Lua/Fish/Bash checks pass. Live previews of
Waybar, Wofi, SwayNC and a normal Kitty were inspected. Kitty startup still shows
Fastfetch and its effective font is Maple Mono NF with background opacity 0.86.
Alacritty was config-validated, not launched. No performance benchmark was run.

A controlled checkerboard backdrop confirmed actual blur rather than just alpha:
high-frequency transmission was about 0.053 for Wofi and 0.076 for SwayNC,
compared with 0.24 expected from unblurred 76% panels. These are a rendering check,
not a performance or perceptual quality score. Fixtures were closed and the
previous workspace restored. Screenshots are under `sakura/previews/liquid-glass-*`.

Pre-change backup (complete affected directories, verified hashes and modes,
package inventory, restore helper):
`~/.config/hyprland-backups/pre-liquid-glass-20261101-090712/`.
To undo this revision, run its `restore.sh`, then reload the desktop using
`sakura/bin/reload`. Current configs are rescued before restoration.

References: [Hyprland acrylic and blur options](https://wiki.hypr.land/configuring/core/config-options/),
[layer blur](https://wiki.hypr.land/configuring/core/rules/layer-rules/),
[GTK4 background-effect behavior](https://github.com/hyprwm/Hyprland/discussions/16507),
and [Kitty background opacity](https://sw.kovidgoyal.net/kitty/conf/#opt-kitty.background_opacity).

### Waybar transparency correction

Waybar's capsule backgrounds were reduced from 72% to 42% opacity, and the visible
colored outline and inset highlights were removed. A transparent 1px border keeps
the existing widget dimensions stable. Font, module placement, click actions, and
all other desktop components retain their settings.

The actual running bar was checked over a temporary 4px checkerboard layer placed
at y=0 behind it. High-frequency transmission under the capsules was near zero
(roughly -0.002 to -0.001 from measurement noise), while the clear gap measured
1.003. This confirms blur inside the capsules and an unaffected transparent gap;
unblurred 42% panels would transmit about 0.58. The test layer was terminated.
The normal desktop preview is `previews/waybar-clear-glass.png`.

Backup and restore helper: the path in
`~/.config/hyprland-backups/latest-waybar-clear-glass.txt`.

### Waybar readability tuning

After the 42% version proved too transparent, capsule opacity was increased to
66%. Maple Mono NF uses weight 500, and secondary labels/icons use #C8BAC6 for
stronger contrast. The border stays invisible, native blur stays enabled, and
module layout and actions are unchanged. GTK CSS parsing passed and the running
bar was reloaded and visually checked in `previews/waybar-readable-glass.png`.
Backup: the path in `~/.config/hyprland-backups/latest-waybar-readability.txt`.

## Sanctuary desktop additions — 1 November 2026

The new overview, dashboard, device controls, clipboard browser, desktop moods and
OSD overlays are documented in [FEATURES.md](FEATURES.md). It includes shortcuts,
runtime details, validation boundaries, mood templates and the restore path. The
Now Playing suggestion was excluded.

Click 桜 for Sanctuary and right-click it for applications; click/right-click the
date for Sanctuary/moods. Existing launcher shortcuts continue to work. Sound,
Wi-Fi, Bluetooth, brightness and battery now open their matching panels.
