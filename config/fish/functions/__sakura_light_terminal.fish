function __sakura_light_terminal --description 'Use Dawn colors only in local Kitty terminals'
    __sakura_local_terminal; or return 1
    set -l mode_file "$HOME/.config/sakura/state/terminal-mode"
    test -r "$mode_file"; or return 1
    read -l mode < "$mode_file"
    test "$mode" = light
end
