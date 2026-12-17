# dotfiles

My macOS development setup for Apple Silicon, rebuilt from one command.

```bash
git clone https://github.com/zacharytwallace/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh     # tools, apps, shell, git, node
./macos.sh                        # optional: system preferences as code
```

`install.sh` is idempotent: re-running it skips anything already in place, and any existing dotfile is moved to `~/.dotfiles-backup/<timestamp>/` before it is replaced with a symlink. Use `./install.sh --skip-brew` to re-link configs without touching Homebrew.

## What it sets up

| Area | Details |
|---|---|
| **Packages** | Everything in `Brewfile`: CLI tools, apps, fonts, VS Code extensions |
| **Python** | uv-managed tools from `uv-tools.txt` (ruff, sqlfluff, pre-commit, harlequin, jupyterlab) |
| **Node** | nvm from its latest release tag, Node 26 as the default |
| **Shell** | zsh + Powerlevel10k, autosuggestions (Tab accepts), syntax highlighting, fzf, zoxide, direnv |
| **Terminal** | Ghostty (Synthwave Everything, quick terminal on Cmd+`) |
| **Git** | SSH commit signing, delta pager, global ignore for `.DS_Store` |
| **macOS** | Fast key repeat, Finder list view + path bar, auto-hiding Dock, screenshots to `~/Pictures/Screenshots`, firewall + stealth mode, automatic security updates |

## Layout

```
install.sh          bootstrap script
macos.sh            system preferences (commented, review before running)
Brewfile            brew bundle dump
uv-tools.txt        Python CLI tools
.zshrc .zprofile    shell config (symlinked to ~)
.p10k.zsh           prompt config
.gitignore_global   global git ignore
ghostty/config      terminal config
```

## Secrets

Nothing secret lives in this repo. API keys go in `~/.secrets` (created with `chmod 600` by `install.sh`, never committed) or in per-project `.envrc` files loaded by direnv.

## Updating

```bash
brew bundle dump --force --file=~/dotfiles/Brewfile
uv tool list | awk '/^[a-z]/{print $1}' > ~/dotfiles/uv-tools.txt
```

Shell and terminal configs are symlinks, so edits to `~/.zshrc` are already edits to this repo; just commit them.
