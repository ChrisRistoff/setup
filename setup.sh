#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS="$SCRIPT_DIR/scripts"

source "$SCRIPTS/utils.sh"

echo -e "${GREEN}"
echo "  ┌─────────────────────────────────────────┐"
echo "  │           Machine Setup Script           │"
echo "  └─────────────────────────────────────────┘"
echo -e "${NC}"

run() {
    bash "$SCRIPTS/$1"
}

run "00-homebrew.sh"
run "01-zsh-setup.sh"
run "02-ssh-key.sh"
run "03-neovim.sh"
run "04-nvm-node.sh"
run "05-tmux.sh"
run "06-global-packages.sh"
run "07-editorconfig.sh"
run "08-macos-defaults.sh"

echo ""
echo -e "${GREEN}════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Setup complete! Restart your terminal.    ${NC}"
echo -e "${GREEN}════════════════════════════════════════════${NC}"
echo ""
echo "Next steps:"
echo "  • Run 'p10k configure' to set up your Powerlevel10k prompt"
echo "  • Install a Nerd Font for p10k icons: https://github.com/romkatv/powerlevel10k#fonts"
echo ""
