#!/usr/bin/env bash
# SAKURA NO KEN · install the dotfiles from this repository.
set -euo pipefail

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
SRC="$REPO_DIR/config"
HOME_DIR=${HOME:?}
CONFIG_DST="${XDG_CONFIG_HOME:-$HOME_DIR/.config}"
DATA_DST="${XDG_DATA_HOME:-$HOME_DIR/.local/share}"
STATE_DST="${XDG_STATE_HOME:-$HOME_DIR/.local/state}"
BACKUP_DIR="$STATE_DST/sakura-no-ken/backup-$(date +%Y%m%d-%H%M%S)"
HOME_ESC=${HOME_DIR//&/\\&}

DO_FIREFOX=0
DO_BUILD=0
DRY_RUN=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

  --firefox    configure the detected Firefox release profile
  --build      compile the optional GTK3/Thunar/Qt6 helper libraries
  --dry-run    show what would be installed without writing anything
  -h, --help   show this help

Without --firefox, browser files are only copied into the repo tree; the
existing Firefox profile and its preferences are left untouched.
EOF
}

while (($#)); do
    case "$1" in
        --firefox) DO_FIREFOX=1 ;;
        --build) DO_BUILD=1 ;;
        --dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

say() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

backup_dest() {
    local dst=$1 rel
    [[ -e "$dst" || -L "$dst" ]] || return 0
    rel=${dst#/}
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    cp -a -- "$dst" "$BACKUP_DIR/$rel"
}

install_file() {
    local src=$1 dst=$2 tmp
    if ((DRY_RUN)); then
        say "install $src -> $dst"
        return 0
    fi
    mkdir -p "$(dirname "$dst")"
    backup_dest "$dst"
    case "$src" in
        *.png|*.jpg|*.jpeg|*.webp|*.xpi|*.so)
            cp -p -- "$src" "$dst"
            ;;
        *)
            tmp="$dst.sakura-install.$$"
            sed "s|@HOME@|$HOME_ESC|g" "$src" >"$tmp"
            chmod --reference="$src" "$tmp" 2>/dev/null || chmod 644 "$tmp"
            mv -f -- "$tmp" "$dst"
            ;;
    esac
}

install_tree() {
    local src_root=$1 dst_root=$2 file rel
    while IFS= read -r -d '' file; do
        rel=${file#"$src_root"/}
        install_file "$file" "$dst_root/$rel"
    done < <(find "$src_root" -type f -print0)
}

install_tree "$SRC/sakura" "$CONFIG_DST/sakura"
if [[ -d "$REPO_DIR/wallpapers" ]]; then
    install_tree "$REPO_DIR/wallpapers" "$CONFIG_DST/sakura/wallpapers/gallery"
fi
for name in hypr waybar wofi swaync kitty alacritty btop fastfetch fish fontconfig; do
    [[ -d "$SRC/$name" ]] && install_tree "$SRC/$name" "$CONFIG_DST/$name"
done
[[ -f "$SRC/starship.toml" ]] && install_file "$SRC/starship.toml" "$CONFIG_DST/starship.toml"
install_file "$SRC/mozilla/native-messaging-hosts/caelestiafox.json" \
    "$CONFIG_DST/mozilla/native-messaging-hosts/caelestiafox.json"
install_file "$SRC/sakura/btop.desktop" "$DATA_DST/applications/btop.desktop"

if ((DO_BUILD)) && ((!DRY_RUN)); then
    for helper in build-gtk-settings build-thunar-theme build-menu-style; do
        say "building $helper"
        if ! bash "$CONFIG_DST/sakura/bin/$helper"; then
            warn "$helper failed; the matching optional feature stays disabled."
        fi
    done
fi

# The overlay only creates symlinks and seed files; it never overwrites a mood.
if ((!DRY_RUN)) && [[ -x "$CONFIG_DST/sakura/bin/build-session" ]]; then
    "$CONFIG_DST/sakura/bin/build-session"
fi

find_firefox_profile() {
    local base candidate profile
    for base in "$CONFIG_DST/mozilla/firefox" "$HOME_DIR/.mozilla/firefox"; do
        [[ -d "$base" ]] || continue
        for candidate in "$base"/*.default-release; do
            [[ -d "$candidate" ]] && { printf '%s\n' "$candidate"; return 0; }
        done
    done
    for base in "$CONFIG_DST/mozilla/firefox" "$HOME_DIR/.mozilla/firefox"; do
        [[ -d "$base" ]] || continue
        for candidate in "$base"/*; do
            [[ -f "$candidate/prefs.js" ]] || continue
            printf '%s\n' "$candidate"
            return 0
        done
    done
    return 1
}

setup_firefox() {
    local profile chrome hostdir legacy
    if ! profile=$(find_firefox_profile); then
        warn "no Firefox profile found; open Firefox once, then re-run with --firefox."
        return 0
    fi
    chrome="$profile/chrome"
    say "configuring Firefox profile: $profile"

    if ((DRY_RUN)); then
        say "enable toolkit.legacyUserProfileCustomizations.stylesheets"
        say "install userChrome.css and sakura.css symlink in $chrome"
        return 0
    fi

    backup_dest "$profile/user.js"
    touch "$profile/user.js"
    if ! grep -q 'toolkit.legacyUserProfileCustomizations.stylesheets' "$profile/user.js"; then
        printf '\n// Sakura Firefox theme — load the toolbar stylesheet.\n' >>"$profile/user.js"
        printf 'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);\n' >>"$profile/user.js"
    fi

    mkdir -p "$chrome"
    backup_dest "$chrome/userChrome.css"
    touch "$chrome/userChrome.css"
    if ! grep -q 'sakura.css' "$chrome/userChrome.css"; then
        printf '@import url("sakura.css");\n' >>"$chrome/userChrome.css"
    fi

    backup_dest "$chrome/sakura.css"
    rm -f -- "$chrome/sakura.css"
    ln -s "$CONFIG_DST/sakura/firefox/sakura.css" "$chrome/sakura.css"

    # Firefox still consults the legacy native-messaging directory on some builds.
    hostdir="$CONFIG_DST/mozilla/native-messaging-hosts"
    legacy="$HOME_DIR/.mozilla/native-messaging-hosts"
    mkdir -p "$legacy"
    backup_dest "$legacy/caelestiafox.json"
    rm -f -- "$legacy/caelestiafox.json"
    ln -s "$hostdir/caelestiafox.json" "$legacy/caelestiafox.json"
    chmod 755 "$CONFIG_DST/sakura/firefox/native_host.py" 2>/dev/null || true

    say "The CaelestiaFox extension is at:"
    say "  $CONFIG_DST/sakura/firefox/vendor/caelestiafox-2.0.xpi"
    say "Install it from about:addons, then restart Firefox."
}

if ((DO_FIREFOX)); then
    setup_firefox
fi

if ((!DRY_RUN)); then
    if [[ -d "$BACKUP_DIR" ]]; then
        say "Backups: $BACKUP_DIR"
    fi
    say ""
    say "SAKURA NO KEN installed."
    say "Log out and back in, or reload with:"
    say "  hyprctl reload && pkill -x waybar; pkill -x swaync"
    say "Then start the bar, notifications and panels from your Hyprland session."
    [[ $DO_FIREFOX -eq 0 ]] && say "Firefox profile setup is opt-in: ./install.sh --firefox"
fi
