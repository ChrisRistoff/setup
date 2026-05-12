#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

# ── Neovim binary ──────────────────────────────────────────────────────────
print_step "Installing Neovim..."
if ! command -v nvim &>/dev/null; then
    brew install neovim
    print_done "Neovim installed."
else
    print_done "Neovim already installed, skipping."
fi

# ── Neovim dependencies ────────────────────────────────────────────────────
print_step "Installing Neovim dependencies..."

if ! command -v rg &>/dev/null; then
    brew install ripgrep
    print_done "ripgrep installed."
else
    print_done "ripgrep already installed, skipping."
fi

if ! command -v tree-sitter &>/dev/null; then
    brew install tree-sitter
    print_done "tree-sitter installed."
else
    print_done "tree-sitter already installed, skipping."
fi

# ── Neovim config ──────────────────────────────────────────────────────────
print_step "Setting up Neovim config..."

NVIM_REPO="git@github.com:ChrisRistoff/kra-nvim2.0-mac.git"
NVIM_CONFIG_DIR="$HOME/.config/nvim"
TMP_NVIM_DIR="$(mktemp -d)"

mkdir -p "$NVIM_CONFIG_DIR"
git clone "$NVIM_REPO" "$TMP_NVIM_DIR"
cp -r "$TMP_NVIM_DIR/." "$NVIM_CONFIG_DIR/"
rm -rf "$TMP_NVIM_DIR"

print_done "Neovim config installed to $NVIM_CONFIG_DIR"

# ── Git global config ──────────────────────────────────────────────────────────
print_step "Configuring Git global settings..."

git config --global core.editor "nvim"

print_done "Git global editor set to nvim."
