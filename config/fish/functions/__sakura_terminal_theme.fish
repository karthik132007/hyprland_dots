function __sakura_terminal_theme --description 'Match Fish highlighting to the current desktop mood'
    if __sakura_local_terminal
        source "$HOME/.config/sakura/state/terminal-colors.fish"
        set -g __sakura_terminal_was_managed 1
    else if set -q __sakura_terminal_was_managed; or set -q __sakura_terminal_was_light
        source "$HOME/.config/fish/conf.d/catppuccin_mocha.fish"
        set -e __sakura_terminal_was_managed
        set -e __sakura_terminal_was_light
    end
end
