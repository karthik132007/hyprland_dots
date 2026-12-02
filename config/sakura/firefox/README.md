# Sakura for Firefox

Firefox follows the existing desktop mood selector: **Blossom Dawn** has cream
surfaces and rose ink; **Jade Dusk** uses charcoal, jade and cherry blossom;
**Ink Night** uses deeper ink and dusty rose. Tabs, toolbars, the address bar,
menus, sidebar and Firefox's built-in new tab use the selected colors. Rounded
tabs, a rounded address bar and Maple Mono match the desktop without changing
webpage fonts or hiding browser controls.

The browser component is the unmodified Mozilla-signed **CaelestiaFox 2.0** by
Soramane. The Sakura native host supplies its documented color-message format.
Its only extension permissions are `theme` and `nativeMessaging`; it does not
need browsing-history, tabs or website permissions. If Dark Reader is enabled,
the upstream bridge also sends it the selected light/dark mode and surface colors.
Dark Reader's own on/off and site controls remain available.

`moods/mood.py` writes `state/firefox-theme.json` on actual mood selections.
The host watches that directory using inotify, pushes the initial mood when
Firefox opens, and pushes changes while Firefox stays open. It accepts no
commands and opens no network ports. Browser restarts keep the signed add-on.
Wallpaper contrast refreshes do not rewrite the Firefox theme.

Files:

- `sakura.css`: shapes and toolbar font; uses the browser's live theme colors.
- `native_host.py`: native-message adapter, limited to the selected mood file.
- `~/.config/mozilla/native-messaging-hosts/caelestiafox.json`: user-level host
  override; the system Caelestia native host and state remain untouched.
- `~/.mozilla/native-messaging-hosts/caelestiafox.json`: a compatibility symlink
  to that manifest. Firefox still uses this legacy lookup for native hosts even
  when profiles live under `.config/mozilla` (Mozilla bug 2005167).
- `vendor/source.json`: download URL, license, version and package checksum.

The active release profile receives an import of `sakura.css` and the stylesheet
preference. Existing profile preferences, add-ons, bookmarks and tabs are kept.
Shape/font changes need a Firefox restart; mood colors update immediately.
Firefox's compositor glass matches Brave's existing focused/inactive opacity
(95%/97%) and uses the shared acrylic blur. This rule is in `hypr/sakura.lua`.

## Recovery and verification

The full pre-install Firefox and Sakura backup is recorded in
`~/.config/hyprland-backups/latest-firefox-moods.txt`. Its directory contains a
verified file manifest and `restore.sh`, which rescues the current trees before
restoring the snapshot. Close Firefox before a full profile restore. The newly
created legacy native-host symlink is recorded in `install.json`; it can be
removed if it still points to the Sakura manifest. Its parent directories can
be removed only when empty.

To disable just the live colors, disable **CaelestiaFox** in Firefox Add-ons.
To remove the rounded styling too, remove the `@import url("sakura.css");` line
from the release profile's `chrome/userChrome.css` and restart Firefox.

All three moods were checked through the native browser theme API, then in a
visible test browser. The signed bridge survived restart. Three native-host
regressions cover framing, atomic changes, invalid/duplicate updates and clean
shutdown. Full mood-selection checks confirm the existing selector publishes
the matching Firefox state. Logs are under `sakura/logs/firefox-live-moods.json`.
Temporary setup browsers and their control ports were closed; the normal
Firefox session runs without setup/debugging flags.

Sources: [CaelestiaFox on Mozilla Add-ons](https://addons.mozilla.org/firefox/addon/caelestiafox/),
[upstream source](https://github.com/caelestia-dots/caelestia/tree/main/firefox),
[Firefox theme API](https://developer.mozilla.org/docs/Mozilla/Add-ons/WebExtensions/API/theme/update),
[native messaging](https://developer.mozilla.org/docs/Mozilla/Add-ons/WebExtensions/Native_messaging).
