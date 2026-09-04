#!/bin/bash
# Puts the MacBook back exactly as it was before ./install.sh ran, using
# the snapshot scripts/snapshot.sh took beforehand. Without a snapshot,
# falls back to `mise bootstrap dotfiles unapply` only (removes this
# repo's symlinks, but can't restore original file content or macOS
# defaults it never captured).
#
# Usage: scripts/restore.sh [backup-dir]   # defaults to the latest snapshot
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${1:-$HOME/.workstation-backup-latest}"

if [ ! -d "$BACKUP_DIR" ]; then
  echo "No snapshot at $BACKUP_DIR." >&2
  echo "(scripts/snapshot.sh must be run BEFORE install.sh to have anything to restore.)" >&2
  echo "" >&2
  echo "Falling back to removing this repo's symlinks only — original file" >&2
  echo "content and macOS defaults will NOT be restored." >&2
  (cd "$REPO_DIR" && mise bootstrap dotfiles unapply)
  exit 0
fi

echo "==> Restoring from $BACKUP_DIR"

echo "==> Removing this repo's symlinks"
(cd "$REPO_DIR" && mise bootstrap dotfiles unapply)

echo "==> Restoring original config files/directories"
if [ -f "$BACKUP_DIR/manifest.tsv" ]; then
  while IFS=$'\t' read -r target safe_name kind; do
    [ -z "$target" ] && continue
    real="${target/#\~/$HOME}"
    src="$BACKUP_DIR/files/$safe_name"
    [ -e "$src" ] || continue
    mkdir -p "$(dirname "$real")"
    rm -rf "$real"
    cp -R "$src" "$real"
    echo "  restored $target"
  done < "$BACKUP_DIR/manifest.tsv"
fi

echo "==> Restoring ~/.zshrc"
if [ -f "$BACKUP_DIR/zshrc" ]; then
  cp "$BACKUP_DIR/zshrc" "$HOME/.zshrc"
  echo "  restored ~/.zshrc"
elif [ -f "$BACKUP_DIR/no-zshrc-marker" ]; then
  rm -f "$HOME/.zshrc"
  echo "  removed ~/.zshrc (didn't exist before install.sh)"
fi

echo "==> Restoring macOS defaults"
if [ -f "$BACKUP_DIR/defaults-values.tsv" ]; then
  while IFS=$'\t' read -r domain key type currenthost status value; do
    [ -z "$domain" ] && continue
    if [ "$status" = "UNSET" ]; then
      if [ "$currenthost" = "1" ]; then
        defaults -currentHost delete "$domain" "$key" 2>/dev/null || true
      else
        defaults delete "$domain" "$key" 2>/dev/null || true
      fi
    else
      if [ "$currenthost" = "1" ]; then
        defaults -currentHost write "$domain" "$key" "-$type" "$value"
      else
        defaults write "$domain" "$key" "-$type" "$value"
      fi
    fi
  done < "$BACKUP_DIR/defaults-values.tsv"
  for app in Dock Finder SystemUIServer; do killall "$app" >/dev/null 2>&1 || true; done
  echo "  restored (some settings need logout/login to fully revert, same as they did to apply)"
fi

echo "==> Restoring desktop wallpaper"
if [ -s "$BACKUP_DIR/wallpaper.txt" ]; then
  ORIGINAL_WALLPAPER="$(cat "$BACKUP_DIR/wallpaper.txt")"
  osascript -e "tell application \"System Events\" to tell every desktop to set picture to \"$ORIGINAL_WALLPAPER\"" 2>/dev/null || true
  echo "  restored"
fi

echo "==> Restoring default browser"
if [ -s "$BACKUP_DIR/default-browser.txt" ] && command -v defaultbrowser >/dev/null; then
  ORIGINAL_BROWSER="$(cat "$BACKUP_DIR/default-browser.txt")"
  defaultbrowser "$ORIGINAL_BROWSER" 2>/dev/null || true
  echo "  restored to $ORIGINAL_BROWSER (macOS may show a confirmation dialog)"
fi

echo ""
echo "==> Restore complete."
echo ""
echo "Homebrew packages were NOT removed — that's deliberately a separate,"
echo "manual step (uninstalling packages is riskier to automate than files"
echo "or defaults). Packages installed since the snapshot:"
if [ -f "$BACKUP_DIR/brew-formulae-before.txt" ] && command -v brew >/dev/null; then
  comm -13 "$BACKUP_DIR/brew-formulae-before.txt" <(brew list --formula 2>/dev/null | sort)
  comm -13 "$BACKUP_DIR/brew-casks-before.txt" <(brew list --cask 2>/dev/null | sort)
  echo "Review the list above, then remove what you don't want with:"
  echo "  brew uninstall <name>"
else
  echo "  (no pre-install package list was captured — nothing to diff)"
fi
