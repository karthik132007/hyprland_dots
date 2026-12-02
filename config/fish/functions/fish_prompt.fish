function fish_prompt
    set -l status_code $status
    __sakura_terminal_theme

    # Catppuccin Mocha colors (same palette as fastfetch / starship)
    set -l blue 89b4fa
    set -l pink f5c2e7
    set -l green a6e3a1
    set -l yellow f9e2af
    set -l red f38ba8
    set -l mauve cba6f7

    # ANSI roles recolor already printed prompts when any desktop mood changes.
    if __sakura_local_terminal
        set blue blue
        set pink magenta
        set green green
        set yellow yellow
        set red red
        set mauve brmagenta
    end

    # Python environment
    if set -q VIRTUAL_ENV
        set_color $mauve
        echo -n "("
        echo -n (path basename $VIRTUAL_ENV)
        echo -n ") "
    else if set -q CONDA_DEFAULT_ENV
        set_color $mauve
        echo -n "("
        echo -n $CONDA_DEFAULT_ENV
        echo -n ") "
    end

    # Username
    set_color $blue
    echo -n (whoami)

    # @
    set_color $pink
    echo -n "@"

    # Host
    set_color $green
    echo -n (prompt_hostname)

    echo -n " "

    # Directory
    set_color $mauve
    echo -n (prompt_pwd)

    # Git
    if command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set -l branch (command git branch --show-current)

        if test -n "$branch"
            set_color $yellow
            echo -n " ($branch)"
        end
    end

    echo

    # Prompt symbol
    if test $status_code -eq 0
        set_color $blue
    else
        set_color $red
    end

    printf '$ '
    set_color normal
end
