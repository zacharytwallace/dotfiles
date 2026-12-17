# dotfiles

My macOS development setup (Apple Silicon).

- **Shell:** zsh + Powerlevel10k, autosuggestions, syntax highlighting
- **Tools:** everything in `Brewfile`

## Restore on a new Mac
    brew bundle --file=Brewfile
    cp .zshrc .zprofile .p10k.zsh ~/
