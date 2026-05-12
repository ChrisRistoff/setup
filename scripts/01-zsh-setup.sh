#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

# ── Oh My Zsh ──────────────────────────────────────────────────────────────
print_step "Installing Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    # RUNZSH=no prevents the installer from launching a new zsh session mid-script
    RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
    print_done "Oh My Zsh installed."
else
    print_done "Oh My Zsh already installed, skipping."
fi

# ── Powerlevel10k ──────────────────────────────────────────────────────────
print_step "Installing Powerlevel10k..."
if [ ! -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
    git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
        "$ZSH_CUSTOM/themes/powerlevel10k"
    print_done "Powerlevel10k installed."
else
    print_done "Powerlevel10k already installed, skipping."
fi

# ── Plugin dependencies (external tools) ─────────────────────────────────
print_step "Installing Zsh plugin dependencies..."

if ! command -v thefuck &>/dev/null; then
    brew install thefuck
    print_done "thefuck installed."
else
    print_done "thefuck already installed, skipping."
fi

if ! command -v tldr &>/dev/null; then
    brew install tldr
    print_done "tldr installed."
else
    print_done "tldr already installed, skipping."
fi

# ── Plugins ────────────────────────────────────────────────────────────────
print_step "Installing Zsh plugins..."

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    echo "Cloning zsh-autosuggestions..."
    git clone https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
else
    print_done "zsh-autosuggestions already installed, skipping."
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    echo "Cloning zsh-syntax-highlighting..."
    git clone https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
else
    print_done "zsh-syntax-highlighting already installed, skipping."
fi

if [ ! -d "$ZSH_CUSTOM/plugins/zsh-vi-mode" ]; then
  echo "Cloning zsh-vi-mode..."
  git clone https://github.com/jeffreytse/zsh-vi-mode \
    "$ZSH_CUSTOM/plugins/zsh-vi-mode"
else
  print_done "zsh-vi-mode already installed, skipping."
fi

# ── Patch ~/.zshrc ─────────────────────────────────────────────────────────
print_step "Configuring ~/.zshrc..."

if grep -q 'ZSH_THEME=' "$ZSHRC"; then
  sed -i '' 's|^ZSH_THEME=.*|ZSH_THEME="powerlevel10k/powerlevel10k"|' "$ZSHRC"
else
  echo 'ZSH_THEME="powerlevel10k/powerlevel10k"' >> "$ZSHRC"
fi

# Replace plugins block — handles single-line and multi-line variants
if grep -q '^plugins=' "$ZSHRC"; then
  perl -i -0pe 's/^plugins=\(.*?\)/plugins=(zsh-syntax-highlighting zsh-autosuggestions zsh-vi-mode thefuck z colored-man-pages tldr git)/ms' "$ZSHRC"
else
  echo 'plugins=(zsh-syntax-highlighting zsh-autosuggestions zsh-vi-mode thefuck z colored-man-pages tldr git)' >> "$ZSHRC"
fi

# Add n=nvim alias if not already present
if ! grep -q "alias n='nvim'" "$ZSHRC"; then
  echo "\nalias n='nvim'" >> "$ZSHRC"
fi

print_done "~/.zshrc theme, plugins, and aliases updated."
