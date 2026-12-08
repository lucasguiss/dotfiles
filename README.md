## Dotfiles Storage

the dotfiles i am using in work/personal computers

## Requirements

- [eza](https://github.com/eza-community/eza)
- [zoxide](https://github.com/ajeetdsouza/zoxide)
- [fzf](https://github.com/junegunn/fzf)
- [pokemon-colorscripts](https://gitlab.com/phoneybadger/pokemon-colorscripts) (optional: without it fastfetch shows the distro logo)
- [starship](https://starship.rs/)
- [fastfetch](https://github.com/fastfetch-cli/fastfetch)
- [JetBrainsMono Nerd Font](https://www.nerdfonts.com/) (use the **Mono** variant in terminals)
- [catpuccin/windows-terminal](https://github.com/catppuccin/windows-terminal)
- [nvm](https://github.com/nvm-sh/nvm)
- [bun](https://bun.com/)

here is how it looks

![amazing-terminal](image.png)

## Ubuntu (26.04, GNOME + Ptyxis)

```bash
./ubuntu/install.sh
```

Re-runnable; installs and configures:

- eza, zoxide, fzf, starship, fastfetch (apt)
- VS Code from the official `.deb` (adds the Microsoft apt repo, so it updates with apt)
- Docker Engine + compose/buildx from Docker's official apt repo, and adds you to the `docker` group (log out and back in afterwards)
- [lazydocker](https://github.com/jesseduffield/lazydocker) to manage containers: pinned version, tarball checked against a pinned sha256
- JetBrainsMono Nerd Font, and Ptyxis set to the Catppuccin Mocha palette with `JetBrainsMono Nerd Font Mono 11`
- `.config/starship.toml` and `.config/fastfetch/config.jsonc` into `~/.config` (existing files are backed up)
- [`ubuntu/bashrc.append`](ubuntu/bashrc.append) appended to `~/.bashrc` (starship, zoxide and fzf init, `ls`/`cd` aliases, fastfetch)
- the `playwright-chromium` Docker image (below)

## Claude Code

Global rules and subagents, without machine-specific settings:

- [`claude/CLAUDE.md`](claude/CLAUDE.md): global rules (approach, communication style, questions vs. actions, verification, model routing)
- [`claude/agents/`](claude/agents): read-only subagents `search` (repo map, tests), `grep` (call sites), `audit` (diff check) on Haiku 5.5, and `architect` (advisor) on Opus 5.5

```bash
mkdir -p ~/.claude/agents
cp claude/agents/*.md ~/.claude/agents/
# Put the rules at the top of ~/.claude/CLAUDE.md, above any machine-specific notes:
cat claude/CLAUDE.md
```

## Docker: `playwright-chromium`

A shared Playwright browser for scripts and agents: Playwright 1.65.3 (Python API) with **Chromium only**, Debian 13, non-root user, no pip in the final image.

Supply chain:

- base image `python:3.13-slim-trixie` pinned by digest
- Python packages pinned by version **and** sha256 ([`requirements.txt`](docker/playwright-chromium/requirements.txt), `pip --require-hashes`)
- `apt-get upgrade` at build time to pick up Debian security fixes
- [`scan.sh`](docker/playwright-chromium/scan.sh) scans the image with Trivy (also pinned by digest) from an exported tar, without giving it the Docker socket

```bash
docker build -t playwright-chromium:1.65.3 -t playwright-chromium:latest docker/playwright-chromium
./docker/playwright-chromium/scan.sh

# run a script from the current directory
docker run --rm --init --ipc=host -v "$PWD:/work" playwright-chromium python script.py

# or run a browser server and connect with chromium.connect("ws://localhost:3000/")
# (the client must use the same Playwright version)
docker run -d --name playwright --init --ipc=host -p 127.0.0.1:3000:3000 playwright-chromium
```

Playwright has no LTS: only the latest stable release gets fixes (Chromium is updated every release). To update, bump the version and hashes in `requirements.txt`, refresh the base image digest, rebuild and run `scan.sh`.
