#!/bin/bash
# macOS system defaults — pushes the OS chrome toward Omarchy's minimalism:
# fast, quiet, gets out of the way. Safe to re-run.
set -euo pipefail

echo "==> Dock: autohide, no bounce, small, no recents"
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.15
defaults write com.apple.dock launchanim -bool false
defaults write com.apple.dock tilesize -int 40
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock mineffect -string "scale"
defaults write com.apple.dock static-only -bool true

echo "==> Menu bar: autohide"
defaults write NSGlobalDomain _HIHideMenuBar -bool true

echo "==> Finder: show path bar, no extension warnings, list view, no .DS_Store on network/USB"
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

echo "==> Keyboard: fast repeat, no press-and-hold accents (matters for h/j/k/l usage)"
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

echo "==> Trackpad/mouse: tap to click, disable natural scroll reversal quirks left as-is"
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1

echo "==> Reduce motion / window animations, closer to Omarchy's <200ms feel"
# com.apple.universalaccess is TCC-protected: writing to it needs the
# calling terminal to have Accessibility permission (System Settings ->
# Privacy & Security -> Accessibility), unlike every other domain this
# script touches. Non-fatal — everything else here still applies either way.
if ! defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null; then
  echo "    (skipped: reduceMotion needs this terminal to have Accessibility"
  echo "     permission — same place you're already enabling it for AeroSpace/"
  echo "     Karabiner; re-run this script after, or toggle Reduce Motion by hand"
  echo "     in System Settings -> Accessibility -> Display)"
fi
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
defaults write NSGlobalDomain NSAutomaticWindowAnimationsEnabled -bool false

echo "==> Screenshots: save to ~/Pictures/Screenshots, no shadow, PNG"
mkdir -p "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
defaults write com.apple.screencapture disable-shadow -bool true
defaults write com.apple.screencapture type -string "png"

echo "==> Restarting affected apps"
for app in Dock Finder SystemUIServer; do
  killall "$app" >/dev/null 2>&1 || true
done

echo "Done. Some settings (menu bar autohide, reduce motion) need logout/login to fully apply."
