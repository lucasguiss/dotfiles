eval "$(starship init bash)"
eval "$(zoxide init bash)"
eval "$(fzf --bash)"

alias ls='eza --icons --long --all'
alias cd='z'

pokemon-colorscripts -n dragapult --no-title > /tmp/fastfetch_pokemon.txt && fastfetch
