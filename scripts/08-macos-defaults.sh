#!/usr/bin/env bash
set -e
source "$(dirname "$0")/utils.sh"

print_step "Applying macOS defaults..."

# ── Keyboard ──────────────────────────────────────────────────────────────
# Faster key repeat (macOS default: 6)
defaults write NSGlobalDomain KeyRepeat -int 2
# Shorter initial delay before repeat (macOS default: 68)
defaults write NSGlobalDomain InitialKeyRepeat -int 15
# Disable press-and-hold accent popup so keys repeat when held (essential for nvim)
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

# ── Caps Lock <-> Escape swap (built-in keyboard only, scoped via SPI) ───
# HID codes: Caps Lock = 0x700000039, Escape = 0x700000029
REMAP='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029},{"HIDKeyboardModifierMappingSrc":0x700000029,"HIDKeyboardModifierMappingDst":0x700000039}]}'
hidutil property --matching '{"Transport":"SPI"}' --set "$REMAP"

# Persist via launchd so the remap survives reboots
PLIST="$HOME/Library/LaunchAgents/com.user.keyremap.plist"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" << 'PLISTEOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.keyremap</string>
    <key>ProgramArguments</key>
    <array>
        <string>/usr/bin/hidutil</string>
        <string>property</string>
        <string>--matching</string>
        <string>{"Transport":"SPI"}</string>
        <string>--set</string>
        <string>{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029},{"HIDKeyboardModifierMappingSrc":0x700000029,"HIDKeyboardModifierMappingDst":0x700000039}]}</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
PLISTEOF
launchctl load "$PLIST"
print_done "Caps Lock <-> Escape swapped on built-in keyboard, persisted via launchd."

# ── Finder ────────────────────────────────────────────────────────────────
defaults write com.apple.finder AppleShowAllFiles              -bool true
defaults write NSGlobalDomain   AppleShowAllExtensions         -bool true
defaults write com.apple.finder ShowPathbar                    -bool true
defaults write com.apple.finder ShowStatusBar                  -bool true
defaults write com.apple.finder FXDefaultSearchScope           -string "SCcf"
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

# ── Dock ──────────────────────────────────────────────────────────────────
defaults write com.apple.dock autohide       -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock show-recents   -bool false

# ── Misc ──────────────────────────────────────────────────────────────────
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true

# Restart affected apps to apply changes
osascript -e 'tell application "Finder" to quit'
sleep 1 && open /System/Library/CoreServices/Finder.app &
osascript -e 'tell application "Dock" to quit'

print_done "macOS defaults applied."
