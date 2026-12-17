# dotfiles

My macOS development setup (Apple Silicon).

- **Terminal:** Ghostty (Synthwave Everything, quick terminal on Cmd+`)
- **Shell:** zsh + Powerlevel10k, autosuggestions, syntax highlighting, fzf, zoxide, direnv
- **Tools:** everything in `Brewfile` (CLI + apps), Python tools in `uv-tools.txt`

## Restore on a new Mac
    brew bundle --file=Brewfile
    xargs -n1 uv tool install < uv-tools.txt
    cp .zshrc .zprofile .p10k.zsh ~/
    mkdir -p ~/.config/ghostty && cp ghostty/config ~/.config/ghostty/
