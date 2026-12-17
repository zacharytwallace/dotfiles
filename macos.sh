#!/usr/bin/env bash
# macos.sh — system preferences as code. Review before running; every
# setting is commented so it is easy to keep, change, or delete.
#
#   ./macos.sh            apply everything
#
# Some changes need a logout or restart to fully apply.

set -euo pipefail

step() { printf '\n\033[1;33m==> %s\033[0m\n' "$1"; }

# Close System Settings so it does not overwrite these changes
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# ---------------------------------------------------------------- keyboard
step "Keyboard"
defaults write NSGlobalDomain KeyRepeat -int 2                  # fast key repeat
defaults write NSGlobalDomain InitialKeyRepeat -int 15          # short delay before repeat
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false  # hold a key = repeat, not accent menu
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false  # straight quotes (code-safe)
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false   # no -- to em dash
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2        # Tab moves through all controls

# ---------------------------------------------------------------- trackpad
step "Trackpad"
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1   # tap to click

# ---------------------------------------------------------------- finder
step "Finder"
defaults write NSGlobalDomain AppleShowAllExtensions -bool true          # show file extensions
defaults write com.apple.finder ShowPathbar -bool true                   # path bar at bottom
defaults write com.apple.finder ShowStatusBar -bool true                 # item count + free space
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"      # list view by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"      # search the current folder
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder _FXSortFoldersFirst -bool true           # folders on top
defaults write com.apple.finder NewWindowTarget -string "PfHm"           # new window opens Home
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # no .DS_Store on network drives
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true      # ...or USB drives
chflags nohidden "$HOME/Library"                                          # show ~/Library

# ---------------------------------------------------------------- dock
step "Dock"
defaults write com.apple.dock autohide -bool true                # hide until hovered
defaults write com.apple.dock autohide-delay -float 0            # appear instantly
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock show-recents -bool false           # no "recent apps" section
defaults write com.apple.dock mineffect -string "scale"          # faster minimize animation
defaults write com.apple.dock mru-spaces -bool false             # keep Spaces in a fixed order

# ---------------------------------------------------------------- screenshots
step "Screenshots"
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool true

# ---------------------------------------------------------------- apps
step "Apps"
defaults write com.apple.TextEdit RichText -int 0               # TextEdit opens plain text
defaults write com.apple.ActivityMonitor ShowCategory -int 0    # Activity Monitor shows all processes

# ---------------------------------------------------------------- security (needs your password)
step "Security (sudo)"
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on >/dev/null
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on >/dev/null
sudo softwareupdate --schedule on >/dev/null 2>&1 || true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticCheckEnabled -bool true
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate CriticalUpdateInstall -bool true
echo "    firewall + stealth on, automatic security updates on"
echo "    FileVault: $(fdesetup status | head -1)"

# ---------------------------------------------------------------- restart affected apps
for app in Finder Dock SystemUIServer; do killall "$app" >/dev/null 2>&1 || true; done
step "Done. Log out and back in for keyboard changes to take full effect."
