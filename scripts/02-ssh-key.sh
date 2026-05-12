#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

print_step "Setting up SSH key for Git..."

mkdir -p "$HOME/.ssh"

# Ask for key name upfront so we can use it consistently throughout
read -r -p "Enter a name for the SSH key file (default: id_ed25519): " key_name
key_name="${key_name:-id_ed25519}"
KEY_PATH="$HOME/.ssh/$key_name"

if [ ! -f "$KEY_PATH" ]; then
  read -r -p "Enter your email address for the SSH key: " git_email
  ssh-keygen -t ed25519 -C "$git_email" -f "$KEY_PATH"

  echo ""
  echo "Your public SSH key:"
  echo ""
  cat "${KEY_PATH}.pub"
  echo ""

  pbcopy < "${KEY_PATH}.pub"
  echo "✓ Public key copied to clipboard."
  echo ""
  echo "Add it to GitHub here: https://github.com/settings/ssh/new"
  echo ""
  read -r -p "Press [Enter] once you have added the key to GitHub and are ready to continue..."

  # Start the agent and add the key now that it is trusted on GitHub
  eval "$(ssh-agent -s)"
  ssh-add --apple-use-keychain "$KEY_PATH"
  print_done "SSH key configured and added to agent."
else
  print_done "SSH key already exists at $KEY_PATH, skipping keygen."
  eval "$(ssh-agent -s)"
  ssh-add --apple-use-keychain "$KEY_PATH" 2>/dev/null || ssh-add "$KEY_PATH"
fi

# ── ~/.ssh/config ──────────────────────────────────────────────────────────
# UseKeychain + AddKeysToAgent make the macOS Keychain passphrase persist
# across terminal sessions so SSH never prompts again after first use.
SSH_CONFIG="$HOME/.ssh/config"
if ! grep -q "IdentityFile.*$key_name" "$SSH_CONFIG" 2>/dev/null; then
  printf "\nHost *\n  AddKeysToAgent yes\n  UseKeychain yes\n  IdentityFile ~/.ssh/%s\n" "$key_name" >> "$SSH_CONFIG"
  chmod 600 "$SSH_CONFIG"
  print_done "~/.ssh/config updated with $key_name."
else
  print_done "~/.ssh/config already references $key_name, skipping."
fi
