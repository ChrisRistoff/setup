#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

print_step "Creating ~/.editorconfig..."

cat > "$HOME/.editorconfig" << 'EOF'
root = true

[*.{rs,ts,tsx,js,spec.js,php,sh,lua,mjs}]
indent_style = space
indent_size = 4
charset = utf-8
trim_trailing_whitespace = true
EOF

print_done "~/.editorconfig created."
