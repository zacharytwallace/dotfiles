#!/usr/bin/env bash
# install.sh — bootstrap a new Mac (Apple Silicon) from this repo.
# Safe to re-run: every step checks before it acts, and any existing
# dotfile is backed up before it is replaced with a symlink.
#
#   git clone https://github.com/zacharytwallace/dotfiles ~/dotfiles
#   cd ~/dotfiles && ./install.sh
#
# Flags:
#   --skip-brew   skip Homebrew and the Brewfile (fast re-link of configs)

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
NODE_VERSION="26"
SKIP_BREW=false
[[ "${1:-}" == "--skip-brew" ]] && SKIP_BREW=true

step() { printf '\n\033[1;33m==> %s\033[0m\n' "$1"; }
ok()   { printf '    \033[32m✓\033[0m %s\n' "$1"; }
warn() { printf '    \033[31m!\033[0m %s\n' "$1"; }

# ---------------------------------------------------------------- preflight
step "Preflight"
[[ "$(uname -s)" == "Darwin" ]] || { warn "macOS only"; exit 1; }
[[ "$(uname -m)" == "arm64" ]] || warn "Not Apple Silicon; Homebrew paths may differ"
ok "macOS $(sw_vers -productVersion) on $(uname -m)"

if ! xcode-select -p >/dev/null 2>&1; then
  step "Installing Xcode Command Line Tools"
  xcode-select --install
  warn "Finish the installer window, then re-run ./install.sh"
  exit 0
fi
ok "Xcode Command Line Tools"

# ---------------------------------------------------------------- homebrew
if [[ "$SKIP_BREW" == false ]]; then
  step "Homebrew"
  if ! command -v brew >/dev/null 2>&1 && [[ ! -x /opt/homebrew/bin/brew ]]; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv)"
  ok "$(brew --version | head -1)"

  step "Brewfile (CLI tools, apps, fonts)"
  brew bundle --file="$DOTFILES/Brewfile"
  ok "Brewfile applied"
else
  eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
fi

# ---------------------------------------------------------------- python tools
step "Python tools (uv)"
if command -v uv >/dev/null 2>&1; then
  while IFS= read -r tool; do
    [[ -z "$tool" || "$tool" == \#* ]] && continue
    if grep -q "^$tool " <<< "$(uv tool list 2>/dev/null)"; then
      ok "$tool (already installed)"
    else
      uv tool install "$tool" && ok "$tool"
    fi
  done < "$DOTFILES/uv-tools.txt"
else
  warn "uv not found; run without --skip-brew first"
fi

# ---------------------------------------------------------------- node
step "Node (nvm, v$NODE_VERSION)"
export NVM_DIR="$HOME/.nvm"
if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
  # Official manual install: clone, then check out the latest release tag
  git clone https://github.com/nvm-sh/nvm.git "$NVM_DIR"
  git -C "$NVM_DIR" checkout -q "$(git -C "$NVM_DIR" describe --abbrev=0 --tags)"
fi
# shellcheck disable=SC1091
set +u; . "$NVM_DIR/nvm.sh"
nvm install "$NODE_VERSION" >/dev/null && nvm alias default "$NODE_VERSION" >/dev/null
set -u
ok "node $(node -v), npm $(npm -v)"

# ---------------------------------------------------------------- symlinks
step "Linking dotfiles (originals backed up to $BACKUP)"
link() {
  local src="$DOTFILES/$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -L "$dest" && "$(readlink "$dest")" == "$src" ]]; then
    ok "$dest (already linked)"; return
  fi
  if [[ -e "$dest" || -L "$dest" ]]; then
    mkdir -p "$BACKUP"; mv "$dest" "$BACKUP/"
  fi
  ln -s "$src" "$dest" && ok "$dest → $1"
}
link .zshrc            "$HOME/.zshrc"
link .zprofile         "$HOME/.zprofile"
link .p10k.zsh         "$HOME/.p10k.zsh"
link .gitignore_global "$HOME/.gitignore_global"
link ghostty/config    "$HOME/.config/ghostty/config"

# ---------------------------------------------------------------- git
step "Git"
git config --global user.name  "Zachary T. Wallace"
git config --global user.email "zacharytristanwallace@gmail.com"
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.excludesfile "$HOME/.gitignore_global"
git config --global core.pager delta
git config --global interactive.diffFilter "delta --color-only"
git config --global gpg.format ssh
ok "identity, delta pager, global ignore"

KEY="$HOME/.ssh/id_ed25519_2026"
if [[ -f "$KEY.pub" ]]; then
  git config --global user.signingkey "$KEY.pub"
  git config --global commit.gpgsign true
  git config --global tag.gpgsign true
  ok "commit signing with $(basename "$KEY")"
else
  warn "No SSH key yet. Create one, then re-run:"
  echo "      ssh-keygen -t ed25519 -C \"zacharytristanwallace@gmail.com\" -f $KEY"
  echo "      ssh-add --apple-use-keychain $KEY"
  echo "      gh auth login && gh ssh-key add $KEY.pub --type authentication && gh ssh-key add $KEY.pub --type signing"
fi

# ---------------------------------------------------------------- secrets
if [[ ! -f "$HOME/.secrets" ]]; then
  touch "$HOME/.secrets" && chmod 600 "$HOME/.secrets"
  ok "created empty ~/.secrets (chmod 600; never committed)"
fi

step "Done"
echo "    Open a new terminal tab to load the shell config."
echo "    Optional: ./macos.sh to apply system preferences."
[[ -d "$BACKUP" ]] && echo "    Replaced files were saved in $BACKUP"
exit 0
