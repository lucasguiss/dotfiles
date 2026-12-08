#!/usr/bin/env bash
# Ubuntu setup (written for 26.04 "resolute", GNOME + Ptyxis). Safe to re-run: every step
# skips what is already in place.
#
# Installs: eza, zoxide, fzf, starship, fastfetch, VS Code (.deb), Docker Engine (official repo),
# lazydocker (pinned + sha256), JetBrainsMono Nerd Font; sets Ptyxis to Catppuccin Mocha;
# copies the starship/fastfetch configs; appends bashrc.append to ~/.bashrc; builds the
# playwright-chromium Docker image.
#
# Usage: ./ubuntu/install.sh   (asks for the sudo password)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SUITE="$(. /etc/os-release && echo "$VERSION_CODENAME")"
ARCH="$(dpkg --print-architecture)"
export DEBIAN_FRONTEND=noninteractive

LAZYDOCKER_VERSION=0.25.2
LAZYDOCKER_SHA256=0d9dbfc26068b218e7ed84b104748cadc6e3cf733c0afd35465306fb39b9523c  # lazydocker_${VERSION}_Linux_x86_64.tar.gz

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
step() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }

step "CLI tools (apt)"
sudo apt-get update -q
sudo apt-get install -y ca-certificates curl jq eza zoxide fzf starship fastfetch

step "VS Code (.deb from code.visualstudio.com)"
if ! command -v code >/dev/null; then
    curl -fL -o "$TMP/code.deb" "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
    # Let the package add the Microsoft apt repo, so VS Code updates with apt.
    echo "code code/add-microsoft-repo boolean true" | sudo debconf-set-selections
    sudo apt-get install -y "$TMP/code.deb"
fi

step "Docker Engine (download.docker.com)"
if ! command -v docker >/dev/null; then
    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc
    sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${SUITE}
Components: stable
Architectures: ${ARCH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF
    sudo apt-get update -q
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo systemctl enable --now docker containerd
fi
# The docker group is root-equivalent; it takes effect after logging out and back in.
id -nG "$USER" | grep -qw docker || sudo usermod -aG docker "$USER"

step "lazydocker ${LAZYDOCKER_VERSION} (GitHub release, sha256-pinned)"
if [ "$(lazydocker --version 2>/dev/null | sed -n 's/^Version: //p')" != "$LAZYDOCKER_VERSION" ]; then
    f="lazydocker_${LAZYDOCKER_VERSION}_Linux_x86_64.tar.gz"
    curl -fsSL -o "$TMP/$f" "https://github.com/jesseduffield/lazydocker/releases/download/v${LAZYDOCKER_VERSION}/$f"
    echo "${LAZYDOCKER_SHA256}  $TMP/$f" | sha256sum -c -
    tar -xzf "$TMP/$f" -C "$TMP" lazydocker
    install -D -m 0755 "$TMP/lazydocker" "$HOME/.local/bin/lazydocker"
fi

step "JetBrainsMono Nerd Font"
FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerd"
if ! fc-list | grep -q "JetBrainsMono Nerd Font Mono"; then
    curl -fsSL -o "$TMP/jbm.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
    mkdir -p "$FONT_DIR"
    # Only the plain and Mono variants (skip Propo and NL).
    tar -xJf "$TMP/jbm.tar.xz" -C "$FONT_DIR" --wildcards 'JetBrainsMonoNerdFont-*.ttf' 'JetBrainsMonoNerdFontMono-*.ttf'
    fc-cache -f >/dev/null
fi

step "Ptyxis: Catppuccin Mocha + JetBrainsMono Nerd Font Mono"
if command -v ptyxis >/dev/null; then
    profile="$(gsettings get org.gnome.Ptyxis default-profile-uuid | tr -d "'")"
    gsettings set "org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/${profile}/" palette 'Catppuccin Mocha'
    gsettings set org.gnome.Ptyxis use-system-font false
    # Use the Mono variant: the plain one draws double-width icons that overlap in the terminal.
    gsettings set org.gnome.Ptyxis font-name 'JetBrainsMono Nerd Font Mono 11'
fi

step "Configs (starship, fastfetch)"
mkdir -p "$HOME/.config/fastfetch"
cp --backup=numbered "$REPO/.config/starship.toml" "$HOME/.config/starship.toml"
cp --backup=numbered "$REPO/.config/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"

step "~/.bashrc"
if ! grep -qF "# --- dotfiles (github.com/lucasguiss/dotfiles) ---" "$HOME/.bashrc"; then
    cp "$HOME/.bashrc" "$HOME/.bashrc.bak-$(date +%F)"
    { echo; cat "$REPO/ubuntu/bashrc.append"; } >> "$HOME/.bashrc"
fi

step "Docker image playwright-chromium"
# sudo: the docker group is not active in this session yet.
sudo docker build -t playwright-chromium:1.65.3 -t playwright-chromium:latest "$REPO/docker/playwright-chromium"
sudo docker image inspect --format 'playwright-chromium image ID: {{.Id}}' playwright-chromium:1.65.3

step "Done. Log out and back in so the docker group applies, then open a new terminal."
