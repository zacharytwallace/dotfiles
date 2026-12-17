# Python 3.13
export PATH="/Library/Frameworks/Python.framework/Versions/3.13/bin:$PATH"

# Homebrew
eval "$(/opt/homebrew/bin/brew shellenv)"

# Rust (cargo)
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Node (nvm)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# Yarn
export PATH="$HOME/.yarn/bin:$HOME/.config/yarn/global/node_modules/.bin:$PATH"

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Local tools (claude-mem etc.)
export PATH="$HOME/.local/bin:$PATH"
