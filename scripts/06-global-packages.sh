#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

# Source NVM so npm is available (same block written to .zshrc by 04-nvm-node.sh)
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

print_step "Installing kra workflow..."

npm i -g kra-workflow

print_done "kra workflow installed."
