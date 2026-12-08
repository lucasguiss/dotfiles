if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
fi

eval "$(starship init bash)"
eval "$(zoxide init bash)"
eval "$(fzf --bash)"

alias ls='eza --icons --long --all'
alias cd='z'

if command -v pokemon-colorscripts >/dev/null; then
    pokemon-colorscripts -n dragapult --no-title > /tmp/fastfetch_pokemon.txt && fastfetch --logo /tmp/fastfetch_pokemon.txt --logo-type file
else
    fastfetch
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
