# Sakura Sanctuary

## Open it

| Action | Shortcut or click |
|---|---|
| Live workspace overview | **Super + Tab**, or right-click the workspaces in Waybar |
| Sanctuary dashboard | **Super + D**, click 桜, or click the date |
| Clipboard history | **Super + Alt + V**, or Dashboard → Clipboard |
| Desktop moods | **Super + Alt + M**, right-click the date, or Dashboard → Moods |
| Sound and microphone | Click the sound indicator |
| Wi-Fi | Click the network indicator |
| Bluetooth | Click Bluetooth |
| Brightness and battery | Click brightness or battery |
| Applications | Existing Super + R / Super + Space, or right-click 桜 |
| Dismiss a panel | **Escape**, close button, or click outside |

Your existing workspace, screenshot, wallpaper, terminal, browser and notification
shortcuts remain. Volume, microphone-mute and brightness keys now display matching
OSD pills. Waybar scrolling also shows those overlays. No Now Playing panel was added.

## What is connected

- Workspace cards contain live window streams. Click a window to focus it, or an
  empty workspace to open it. Streams stop when the overview closes.
- The dashboard includes a calendar, Rajahmundry weather, battery status and a
  25-minute focus timer. Its deadline survives panel/process restarts; completion
  produces one Sanctuary notification. Start, pause and reset are available.
- Weather uses Open-Meteo and caches results for 30 minutes. The city field can be
  changed. An offline result is labeled rather than replaced with invented data.
- Sound controls use PipeWire/WirePlumber: output volume, microphone gain, mute,
  and default input/output device selection. Volume is capped at 100%.
- Wi-Fi lists actual nearby networks and connects saved profiles. New connections
  use the existing GTK network settings for credentials. The right-click shortcut
  still opens full settings.
- Bluetooth lists paired/connected devices, supports connecting/disconnecting and
  adapter power, and opens the existing GTK manager for pairing new devices.
- Clipboard history reads the existing cliphist database and watchers. Search
  text, see image thumbnails, click to copy, and pin/unpin items. Pins live under
  `sakura/state/pins/`, with private directory/file permissions. Original history
  is not deleted by the UI; pins keep their own copy.

## Desktop moods

**Blossom Dawn** uses light cream and rose ink. **Jade Dusk** keeps the Sakura pink,
jade and plum palette. **Ink Night** uses deeper backgrounds and dusty accents.

Panels, Waybar, Wofi, SwayNC, scoped GTK/Qt colors, terminal palettes, menu colors,
lock-screen colors and window borders participate. Newly opened apps and terminals
pick up the selected mood; existing app windows may need reopening. Wofi retains
its two columns, pink emphasis, size and icons. Fonts and icon-theme settings are
not generated or replaced.

Firefox also follows all three moods live through the installed, Mozilla-signed
CaelestiaFox bridge and a Sakura native host. Tabs, address bar, menus, sidebar
and Firefox's new tab receive matching colors; rounded controls and Maple Mono
complete the browser styling. No restart is needed when selecting a mood.
The active release profile is configured; the older Nightly profile is untouched.
Details, upstream attribution and recovery notes are in `firefox/README.md`.

Firefox also uses Brave's existing glass rule: 95% opacity when focused, 97%
when inactive, with the desktop's existing acrylic blur. Thunar's blur and its
86%/82% window opacity are unchanged. Its file area, sidebar, toolbar, selection
and text now follow all three moods live through a Thunar-only GTK3 module.
Navigation icons have flat, borderless buttons. The sidebar has 14px rounded
corners and a 6px inset. These styles are retained in all three moods.
The module watches the generated `state/thunar.css`; it does not alter icons,
fonts, blur, opacity or settings in other GTK applications. It is registered in GTK3
settings and the existing scoped launcher. Rebuild it with
`sakura/bin/build-thunar-theme` if needed. Palette source:
`moods/templates/sakura/state/thunar.css`.

Blossom Dawn gives Kitty a dedicated dark-ink palette on 74% opaque warm white,
with softer Hyprland acrylic blur behind it (size 12, three passes, clarity 0.12).
The blur strength is shared by the desktop's other glass surfaces.
New Kitty sessions support live opacity
changes while the text remains fully opaque.
Fish highlighting, the existing prompt and Fastfetch use terminal palette roles
inside local Kitty sessions. Existing output follows mood changes: dark ink in
Blossom Dawn, lighter colors in Jade Dusk and Ink Night. Each dark mood has its
own contrasting palette. Mood selection reloads mapped Kitty instances without
typing into shells or restarting commands. Reopen terminals created before this
update once to replace their already printed fixed RGB colors.
The original Fish/Fastfetch preferences stay available outside local Kitty and
in remote sessions. btop keeps the current terminal when
started from a shell; its light configuration is generated from the normal btop
preferences when a mood is selected. An explicit app configuration takes priority.

Your current tuned appearance was retained after testing. Selecting a mood applies
its colors and a wallpaper-aware Waybar opacity floor so bright wallpapers do not
wash out its text. Wallpaper selection stays with skwd. A lightweight 30-second
check updates only Waybar contrast after an actual wallpaper change; it does not
switch moods or replace the wallpaper.

Mood source templates are under `sakura/moods/templates/`. Make persistent theme
edits there: applying a mood renders these managed visual files again. The full
keybinding and monitor config is not a mood template.

## Runtime and recovery

Sakura uses a local Quickshell 0.3.2 runtime plus its missing libdwarf/cpptrace
libraries under `sakura/runtime/arch/`. The official Arch packages and their
signatures are retained in `runtime/packages/`; source URLs and hashes are in
`runtime/packages.json`. Signatures were checked with the installed Arch keyring.
No system package was installed. Runtime refresh source: `runtime/fetch.py`.

Hyprland starts one shell and one local Python bridge through `sakura-shell.lua`.
`bin/panel` starts it again if needed. Idle panels do not run device polling or
window captures; the wallpaper check continues every 30 seconds. A running focus
timer keeps its lightweight clock active. Audio, network and Bluetooth details
refresh only while panels are open. Both new panel types use the existing native
Hyprland blur and a shared 180ms transition.

To restart only these additions:

```sh
~/.config/sakura/bin/qs -p ~/.config/sakura/shell kill
~/.config/sakura/bin/panel dashboard
```

Pre-change backup:
`~/.config/hyprland-backups/pre-sanctuary-features-20261101-092248/`.
Run its `restore.sh` to undo this revision. It stops only this Sakura shell,
rescues current config trees, and restores the saved files. The restore helper
was tested against a temporary target; it was not run on your real configuration.

## Verification

Native Hyprland parsing and live `configerrors` passed. All three moods were
applied and visually checked on an empty workspace, then the original theme and
workspace were restored. Live preview frame changes and Escape dismissal were
verified. Real audio/brightness setters were checked at their existing values;
Wi-Fi discovery and active-network detection were verified. Network switching,
Bluetooth pairing, locking, and a full logout/login were not triggered during tests.

Five isolated backend tests cover cliphist text/image decoding, pin persistence,
copy payloads, focus controls, escaped network names and rejected actions. The
copy test uses an isolated clipboard database and captures the output payload;
it does not replace your desktop clipboard. A Qt Quick test verifies that dragging
a slider emits the new value and accepts the device response. GTK3/GTK4 CSS,
JSON/TOML/schema and Lua/Fish/Bash validation also pass.

Qt may log portal identity or Wayland text-input warnings while panels open/close.
The final runtime check found no QML load, binding or reference errors. Logs and
verification records are under `sakura/logs/`.

References: [Quickshell IPC](https://quickshell.org/docs/v0.3.1/types/Quickshell.Io/IpcHandler/),
[live capture](https://quickshell.org/docs/v0.3.1/types/Quickshell.Wayland/ScreencopyView/),
[Hyprland integration](https://quickshell.org/docs/v0.3.1/types/Quickshell.Hyprland/Hyprland/),
[Open-Meteo](https://open-meteo.com/en/docs).
