#!/usr/bin/env bash
# wofi-fuzzy.sh — typo-tolerant app launcher for wofi
#
# Why this exists: wofi's native `matching=fuzzy` is subsequence-only.
#   "ffox" -> Firefox ✅   but   "fierfox" (transposed), "chrme", "vsocde" ❌
# This wrapper adds a "Did you mean …?" fallback using fuzzy-match.py
# (stdlib-only Damerau-Levenshtein + subsequence + SequenceMatcher).
#
# Usage:
#   wofi-fuzzy.sh                  # normal launcher (drun + typo fallback)
#   wofi-fuzzy.sh "fierfox"        # non-interactive: launch best match for query
#   Bind to $mod+D in Hyprland / sway / i3 instead of plain `wofi --show drun`.
#
# Requires: wofi, python3. No extra packages.
set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MATCHER="$SCRIPT_DIR/fuzzy-match.py"
CONF="$SCRIPT_DIR/config"

launch_name() {
  # Launch installed app by visible Name via gtk-launch or dex or gtk-launch fallback.
  # $1 = app Name as shown in .desktop
  local name="$1" desktop="" d
  for d in "$HOME/.local/share/applications" "/usr/share/applications" \
           "$HOME/.local/share/flatpak/exports/share/applications" \
           "/var/lib/flatpak/exports/share/applications"; do
    [ -d "$d" ] || continue
    desktop="$(grep -l -m1 -F "Name=$name" "$d"/*.desktop 2>/dev/null | head -n1)"
    [ -n "$desktop" ] && break
  done
  if [ -z "$desktop" ]; then
    notify-send "wofi-fuzzy" "App not found: $name" 2>/dev/null || true
    return 1
  fi
  local id
  id="$(basename "$desktop" .desktop)"
  if command -v gtk-launch >/dev/null 2>&1; then
    gtk-launch "$id" &
  elif command -v dex >/dev/null 2>&1; then
    dex "$desktop" &
  else
    # last resort: parse Exec= line
    local exec_line
    exec_line="$(grep -m1 '^Exec=' "$desktop" | cut -d= -f2- | sed 's/ %[fFuUick]//g')"
    # shellcheck disable=SC2086
    setsid sh -c "$exec_line" >/dev/null 2>&1 < /dev/null &
  fi
}

# --- non-interactive mode: wofi-fuzzy.sh "fierfox" ---
if [ $# -gt 0 ]; then
  query="$*"
  best="$(python3 "$MATCHER" --best "$query" 2>/dev/null || true)"
  if [ -n "$best" ]; then
    launch_name "$best"
    exit 0
  else
    notify-send "wofi-fuzzy" "No match for: $query" 2>/dev/null || echo "No match for: $query" >&2
    exit 1
  fi
fi

# --- interactive mode ---
# 1. Try native drun first (fast, icons, handles 90% incl. subsequence fuzzy).
pick="$(wofi --show drun --conf "$CONF" --print-command 2>/dev/null | head -n1 || true)"

if [ -n "${pick:-}" ]; then
  # wofi --print-command in drun mode prints the Exec command; run it.
  # If it looks like an app Name instead, launch by name.
  if printf '%s' "$pick" | grep -q '[ /]'; then
    setsid sh -c "$pick" >/dev/null 2>&1 < /dev/null &
  else
    launch_name "$pick" || setsid sh -c "$pick" >/dev/null 2>&1 < /dev/null &
  fi
  exit 0
fi

# 2. User typed something wofi couldn't match (likely a typo) and hit Enter
#    with --print-command empty... fall through: ask wofi dmenu for the raw query.
#    NOTE: wofi drun swallows the query on empty result, so re-prompt via dmenu
#    only if user re-runs; simpler: get last query attempt via dmenu history file?
#    Practical approach: pop a dmenu asking for retry, then typo-correct it.
query="$(echo "" | wofi --dmenu --conf "$CONF" --prompt "No match — retry spelling…" --print-command 2>/dev/null || true)"
[ -z "${query:-}" ] && exit 0

best="$(python3 "$MATCHER" --best "$query" 2>/dev/null || true)"
if [ -z "$best" ]; then
  notify-send "wofi-fuzzy" "No match for: $query" 2>/dev/null || true
  exit 1
fi

# 3. Confirm correction (Enter = yes, Esc = no)
confirm="$(printf 'Yes — launch %s\nNo' "$best" | wofi --dmenu --conf "$CONF" --prompt "Did you mean '$best'?" 2>/dev/null || true)"
case "$confirm" in
  Yes*) launch_name "$best" ;;
  *) exit 0 ;;
esac
