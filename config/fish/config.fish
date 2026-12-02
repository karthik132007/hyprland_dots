# Greeting
set -g fish_greeting
set -g __fish_git_prompt_showdirtystate yes
set -g __fish_git_prompt_showstashstate yes
set -g __fish_git_prompt_showuntrackedfiles yes
set -g __fish_git_prompt_showupstream auto
set -g __fish_git_prompt_showcolorhints yes

# Starship

# Aliases
alias ls="eza --icons"
alias ll="eza -lah --icons"
alias la="eza -a --icons"
alias tree="eza --tree --icons"
alias cat="bat"
alias cls="clear"
alias nv="nvim"


# Better cd
zoxide init fish | source
alias cd="z"

# Fastfetch on startup
if status is-interactive
    fastfetch
end

# Prompt: use fish_prompt.fish (electron@archlinux ~ / $) in every session.
# The starship configs are kept at ~/.config/starship.toml and
# ~/.config/sakura/starship.toml, but starship is not initialized here,
# so it can no longer replace the fish prompt in Hyprland.
# To use starship in fish again, source ~/.config/sakura/fish.fish below.

# Text colors: Catppuccin Mocha, same palette as fastfetch and starship.
source "$HOME/.config/fish/conf.d/catppuccin_mocha.fish"
