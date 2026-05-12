#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

print_step "Installing tmux..."

if ! command -v tmux &>/dev/null; then
    brew install tmux
    print_done "tmux installed."
else
    print_done "tmux already installed, skipping."
fi
