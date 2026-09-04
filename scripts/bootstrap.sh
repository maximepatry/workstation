#!/bin/bash
# Full bootstrap, idempotent — safe to re-run any time (e.g. after editing
# the Brewfile or pulling repo updates).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ "$(uname)" != "Darwin" ]; then
  echo "This is a macOS-only setup." >&2
  exit 1
fi

echo "==> Snapshotting current state (so scripts/restore.sh can undo this run)"
"$REPO_DIR/scripts/snapshot.sh"

echo "==> Homebrew"
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "==> brew bundle (Brewfile)"
brew bundle --file="$REPO_DIR/Brewfile"

echo "==> Setting Firefox as the default browser"
# macOS shows a one-time native confirmation dialog the first time an app's
# default-handler registration changes — this triggers it, you still have
# to click "Use Firefox".
defaultbrowser firefox || true

echo "==> Applying dotfiles (mise.toml [dotfiles]) — see mise.toml"
# --force: every "imported as-is" entry's source is a straight copy of the
# real file it's replacing, so the target is always a real (non-symlink)
# file/dir the first time this runs, not a symlink — mise's plain-apply
# safety check refuses that unconditionally, by design, regardless of
# whether content matches. scripts/snapshot.sh (just ran, above) is what
# actually makes this safe: if anything here goes wrong, scripts/restore.sh
# puts the real pre-symlink files back from that snapshot.
(cd "$REPO_DIR" && mise bootstrap dotfiles apply --force --yes)

echo "==> macOS system defaults"
"$REPO_DIR/macos/defaults.sh"

echo "==> Desktop wallpaper + accent color (theme/palette.md)"
"$REPO_DIR/macos/wallpaper.sh"
"$REPO_DIR/macos/accent-color.sh"

echo "==> Starting background services"
brew services start herdr
# borders is launched by aerospace.toml's own after-startup-command, not a service

echo ""
echo "==> Bootstrap complete. Manual steps still required (macOS won't allow"
echo "    these to be scripted):"
echo "  1. System Settings -> Privacy & Security -> Accessibility: enable"
echo "     AeroSpace and Karabiner-Elements."
echo "  2. Log out/in (or reboot) so Karabiner's Caps Lock -> Hyper remap and"
echo "     the menu-bar/reduce-motion defaults fully apply."
echo "  3. Open Maccy and set its hotkey to Hyper+V — see config/maccy/README.md"
echo "  4. Open Raycast, complete its onboarding, and set its launcher hotkey"
echo "     to Hyper+Space."
echo "  5. Launch AeroSpace once from /Applications so it appears in the menu bar."
echo "  6. If macOS popped a dialog asking to confirm Firefox as your default"
echo "     browser, click 'Use Firefox' (Settings -> Firefox -> confirm otherwise)."
echo "  7. Check System Settings -> Appearance -> Accent color landed on Orange —"
echo "     that mapping isn't in Apple's public docs, verify it once (see"
echo "     macos/accent-color.sh)."
echo ""
echo "To undo everything this script just did: scripts/restore.sh"
echo "See docs/keybindings.md for the full keybinding cheat sheet."
