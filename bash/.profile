. $HOME/.bashrc

# Let GPG/pinentry know which terminal to use for passphrase prompts.
if [ -t 1 ]; then
	export GPG_TTY="$(tty)"
	gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1 || true
fi
