function fastfetch --wraps=fastfetch --description 'Follow the terminal palette in every desktop mood'
    # An explicitly supplied configuration always wins.
    for arg in $argv
        switch "$arg"
            case -c --config '--config=*' '-c?*'
                command fastfetch $argv
                return $status
        end
    end
    if __sakura_local_terminal; and test -r "$HOME/.config/sakura/state/fastfetch-terminal.jsonc"
        command fastfetch --config "$HOME/.config/sakura/state/fastfetch-terminal.jsonc" $argv
    else
        command fastfetch $argv
    end
end
