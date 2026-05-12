#!/usr/bin/env bash
# reset.sh — undoes everything setup.sh installs, for clean re-testing.

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_step() { echo -e "\n${YELLOW}==> $1${NC}"; }
print_done() { echo -e "${GREEN}[DONE]${NC} $1"; }
print_warn() { echo -e "${RED}[SKIP]${NC} $1"; }

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo -e "${RED}"
echo "  This will remove:"
echo "    • Oh My Zsh (restores original ~/.zshrc backup)"
echo "    • Powerlevel10k theme"
echo "    • zsh-autosuggestions, zsh-syntax-highlighting, zsh-vi-mode"
echo "    • thefuck, tldr (brew packages)"
echo "    • Neovim config at ~/.config/nvim/"
echo "    • Neovim binary (brew)"
echo "    • ripgrep, tree-sitter (brew)"
echo "    • NVM + installed Node versions"
echo "    • tmux (brew)"
echo "    • kra-workflow (npm global)"
echo "    • ~/.editorconfig"
echo "    • macOS defaults (key repeat, Finder, Dock tweaks)"
echo "    • Caps Lock<->Escape remap + launchd plist"
echo "    • ~/.ssh/config entries added by setup"
echo "    • SSH key (will ask separately)"
echo -e "${NC}"

read -r -p "Are you sure you want to reset? [y/N] " confirm
[[ "$confirm" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }

# ── Oh My Zsh ───────────────────────────────────────────────────────────────
print_step "Removing Oh My Zsh..."
if [ -d "$HOME/.oh-my-zsh" ]; then
  # Restore the zshrc backup OMZ made before installing
  if [ -f "$HOME/.zshrc.pre-oh-my-zsh" ]; then
    cp "$HOME/.zshrc.pre-oh-my-zsh" "$HOME/.zshrc"
    print_done "Restored ~/.zshrc from ~/.zshrc.pre-oh-my-zsh"
  fi
  rm -rf "$HOME/.oh-my-zsh"
  rm -f "$HOME/.p10k.zsh"
  print_done "Oh My Zsh removed."
else
  print_warn "Oh My Zsh not found, skipping."
fi

# ── Brew packages installed by setup ────────────────────────────────────────
print_step "Removing brew packages installed by setup..."
for pkg in thefuck tldr neovim ripgrep tree-sitter tmux; do
  if brew list --formula "$pkg" &>/dev/null 2>&1; then
    brew uninstall "$pkg" && print_done "$pkg removed."
  else
    print_warn "$pkg not installed via brew, skipping."
  fi
done

# ── NVM + Node ──────────────────────────────────────────────────────────────
print_step "Removing NVM..."
if [ -d "$HOME/.nvm" ]; then
  rm -rf "$HOME/.nvm"
  # Remove NVM block from zshrc
  perl -i -0pe 's/\n# NVM\nexport NVM_DIR.*?bash_completion" \]\].*?\n//ms' "$HOME/.zshrc" 2>/dev/null || true
  print_done "NVM removed."
else
  print_warn "NVM not found, skipping."
fi

# ── kra-workflow ─────────────────────────────────────────────────────────────
print_step "Removing kra-workflow..."
if npm list -g kra-workflow &>/dev/null 2>&1; then
  npm uninstall -g kra-workflow && print_done "kra-workflow removed."
else
  print_warn "kra-workflow not installed globally, skipping."
fi

# ── Neovim config ────────────────────────────────────────────────────────────
print_step "Removing Neovim config..."
if [ -d "$HOME/.config/nvim" ]; then
  rm -rf "$HOME/.config/nvim"
  print_done "~/.config/nvim removed."
else
  print_warn "~/.config/nvim not found, skipping."
fi

# ── .editorconfig ────────────────────────────────────────────────────────────
print_step "Removing ~/.editorconfig..."
if [ -f "$HOME/.editorconfig" ]; then
  rm "$HOME/.editorconfig"
  print_done "~/.editorconfig removed."
else
  print_warn "~/.editorconfig not found, skipping."
fi

# ── macOS defaults ────────────────────────────────────────────────────────────
print_step "Reverting macOS defaults..."
defaults delete NSGlobalDomain KeyRepeat                            2>/dev/null && print_done "KeyRepeat reset." || true
defaults delete NSGlobalDomain InitialKeyRepeat                     2>/dev/null && print_done "InitialKeyRepeat reset." || true
defaults delete NSGlobalDomain ApplePressAndHoldEnabled             2>/dev/null && print_done "ApplePressAndHoldEnabled reset." || true
defaults delete com.apple.finder AppleShowAllFiles                  2>/dev/null || true
defaults delete NSGlobalDomain   AppleShowAllExtensions             2>/dev/null || true
defaults delete com.apple.finder ShowPathbar                        2>/dev/null || true
defaults delete com.apple.finder ShowStatusBar                      2>/dev/null || true
defaults delete com.apple.finder FXDefaultSearchScope               2>/dev/null || true
defaults delete com.apple.finder FXEnableExtensionChangeWarning     2>/dev/null || true
defaults delete com.apple.dock   autohide                           2>/dev/null || true
defaults delete com.apple.dock   autohide-delay                     2>/dev/null || true
defaults delete com.apple.dock   show-recents                       2>/dev/null || true
defaults delete com.apple.desktopservices DSDontWriteNetworkStores  2>/dev/null || true
print_done "macOS defaults reverted."

# ── Caps Lock <-> Escape remap ────────────────────────────────────────────────
print_step "Clearing key remap..."
hidutil property --matching '{"Transport":"SPI"}' --set '{"UserKeyMapping":[]}' 2>/dev/null || true
PLIST="$HOME/Library/LaunchAgents/com.user.keyremap.plist"
if [ -f "$PLIST" ]; then
  launchctl unload "$PLIST" 2>/dev/null || true
  rm "$PLIST"
  print_done "Key remap cleared and launchd plist removed."
else
  print_warn "Key remap plist not found, skipping."
fi

# Restart Finder and Dock to apply reverted defaults
osascript -e 'tell application "Finder" to quit'
sleep 1 && open /System/Library/CoreServices/Finder.app &
osascript -e 'tell application "Dock" to quit'

# ── SSH config ────────────────────────────────────────────────────────────────
print_step "Cleaning ~/.ssh/config..."
if [ -f "$HOME/.ssh/config" ]; then
  # Remove the block added by setup (Host * block with UseKeychain)
  perl -i -0pe 's/\nHost \*\n  AddKeysToAgent yes\n  UseKeychain yes\n  IdentityFile [^\n]+\n//g' "$HOME/.ssh/config"
  print_done "SSH config block removed."
else
  print_warn "~/.ssh/config not found, skipping."
fi

# ── SSH key ────────────────────────────────────────────────────────────────
print_step "SSH key..."
echo "Found SSH keys in ~/.ssh/:"
ls "$HOME/.ssh/"*.pub 2>/dev/null || echo "  (none)"
echo ""
read -r -p "Delete SSH key(s)? This cannot be undone. [y/N] " del_key
if [[ "$del_key" =~ ^[Yy]$ ]]; then
  rm -f "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ed25519.pub" 2>/dev/null || true
  print_done "SSH key removed (remember to remove it from GitHub too)."
else
  print_warn "SSH key kept."
fi

# ── Git global config ─────────────────────────────────────────────────────
print_step "Reverting git global editor..."
git config --global --unset core.editor 2>/dev/null && print_done "git core.editor unset." || print_warn "core.editor not set, skipping."

echo ""
echo -e "${GREEN}Reset complete. You can now run setup.sh again.${NC}"
echo ""
