function __sakura_local_terminal --description 'Use desktop colors only in local Kitty sessions'
    set -q KITTY_WINDOW_ID; and set -q HYPRLAND_INSTANCE_SIGNATURE; or return 1
    not set -q SSH_CONNECTION
end
