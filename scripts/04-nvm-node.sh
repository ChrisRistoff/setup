#!/usr/bin/env bash

set -e
source "$(dirname "$0")/utils.sh"

# ── NVM ────────────────────────────────────────────────────────────────────
print_step "Installing NVM..."

if [ ! -d "$HOME/.nvm" ]; then
    NVM_LATEST=$(curl -s https://api.github.com/repos/nvm-sh/nvm/releases/latest | grep '"tag_name"' | cut -d'"' -f4)
    curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_LATEST}/install.sh" | bash

    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

    # The NVM installer auto-appends to .zshrc; double-check it's there as a safety net
    if ! grep -q 'NVM_DIR' "$ZSHRC"; then
        cat >> "$ZSHRC" << 'NVMEOF'

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
NVMEOF
    fi

    print_done "NVM installed."
else
    print_done "NVM already installed, skipping."
    export NVM_DIR="$HOME/.nvm"
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
fi

# ── Node ───────────────────────────────────────────────────────────────────
print_step "Installing Node.js..."

read -r -p "Which Node version would you like to install? (e.g. 22, 20, lts): " node_version
nvm install "$node_version"
nvm use "$node_version"
nvm alias default "$node_version"

print_done "Node $node_version installed and set as default."
