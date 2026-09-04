#!/bin/bash
# Sets the macOS system accent + text-highlight color to Braun orange
# (theme/palette.md accent.orange = #ed7d05). Safe to re-run; fully
# reversible with:
#   defaults delete NSGlobalDomain AppleAccentColor
#   defaults delete NSGlobalDomain AppleHighlightColor
set -euo pipefail

# AppleAccentColor is not in Apple's public defaults(1) docs; this mapping
# (-1 graphite, 0 red, 1 orange, 2 yellow, 3 green, 4 blue, 5 purple,
# 6 pink, unset = Multicolor) is long-standing, widely corroborated
# community documentation, not something this repo could fetch-verify
# against an official source. Check System Settings -> Appearance after
# running; it's a one-click, harmless fix if it's ever wrong.
defaults write NSGlobalDomain AppleAccentColor -int 1

# AppleHighlightColor is documented (real format confirmed against a
# well-known reference dotfiles script): "R G B" as 0.0-1.0 floats.
# 0.929400 0.490200 0.019600 == #ed7d05.
defaults write NSGlobalDomain AppleHighlightColor -string "0.929400 0.490200 0.019600"

echo "Accent + highlight color set to Braun orange (#ed7d05)."
echo "Some apps need a restart (or logout/login) to pick it up."
