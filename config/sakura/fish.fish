# Loaded at the end of config.fish only inside Hyprland.
set -gx STARSHIP_CONFIG "$HOME/.config/sakura/starship.toml"
set -g fish_color_normal F4EAF0
set -g fish_color_command F2A7B5
set -g fish_color_keyword D5B77A
set -g fish_color_param D7CBD3
set -g fish_color_option D5B77A
set -g fish_color_quote 8CCBB5
set -g fish_color_redirection D5B77A
set -g fish_color_end F2A7B5
set -g fish_color_error E69AA7
set -g fish_color_comment 7E707B
set -g fish_color_autosuggestion 7E707B
set -g fish_color_operator F2A7B5
set -g fish_color_escape 8CCBB5
set -g fish_color_cwd F2A7B5
set -g fish_color_user D5B77A
set -g fish_color_host A99BA5
set -g fish_color_search_match --background=40353F
set -g fish_color_selection --background=40353F
set -g fish_pager_color_prefix F2A7B5 --bold
set -g fish_pager_color_completion F4EAF0
set -g fish_pager_color_description A99BA5
set -g fish_pager_color_selected_background --background=40353F
if type -q starship
    starship init fish | source
end
