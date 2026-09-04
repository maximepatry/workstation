#!/bin/bash
# Captures the current, pre-install state of everything install.sh is about
# to touch, so scripts/restore.sh can put the machine back exactly as it is
# right now. Run this BEFORE ./install.sh — it only knows how to capture
# what's actually there, so running it after install.sh would snapshot the
# *new* state, not the one you want back.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME/.workstation-backup-$STAMP"
mkdir -p "$BACKUP_DIR/files"

echo "==> Snapshotting current state to $BACKUP_DIR"

echo "  -> dotfile targets (from mise.toml)"
python3 - "$REPO_DIR/mise.toml" "$BACKUP_DIR" <<'PYEOF'
import os
import shutil
import sys
import tomllib

mise_path, backup_dir = sys.argv[1], sys.argv[2]
files_dir = os.path.join(backup_dir, "files")

with open(mise_path, "rb") as f:
    cfg = tomllib.load(f)

manifest = []
for target, entry in cfg.get("dotfiles", {}).items():
    # Edit entries (block/line, e.g. the ~/.zshrc source line) don't own a
    # whole file — handled separately below as a plain ~/.zshrc backup.
    if isinstance(entry, dict) and ("block" in entry or "line" in entry):
        continue
    real = os.path.expanduser(target)
    if os.path.islink(real):
        # Already symlinked (re-running after a previous install) — nothing
        # real left to capture; don't snapshot our own symlink.
        continue
    if not os.path.exists(real):
        # Didn't exist before this repo touched it (e.g. tmux/starship
        # configs this repo designed from scratch). Nothing to restore TO
        # — absent is the correct "before" state, so just skip it; restore.sh
        # leaves it removed after `mise bootstrap dotfiles unapply`.
        continue
    safe_name = target.replace("/", "__")
    dest = os.path.join(files_dir, safe_name)
    if os.path.isdir(real):
        shutil.copytree(real, dest, symlinks=True)
    else:
        shutil.copy2(real, dest)
    kind = "dir" if os.path.isdir(real) else "file"
    manifest.append(f"{target}\t{safe_name}\t{kind}")

with open(os.path.join(backup_dir, "manifest.tsv"), "w") as f:
    f.write("\n".join(manifest) + ("\n" if manifest else ""))
print(f"     captured {len(manifest)} real path(s)")
PYEOF

echo "  -> ~/.zshrc"
if [ -f "$HOME/.zshrc" ]; then
  cp "$HOME/.zshrc" "$BACKUP_DIR/zshrc"
else
  touch "$BACKUP_DIR/no-zshrc-marker"
fi

echo "  -> macOS defaults (dock, finder, keyboard, trackpad, screencapture, accent color)"
# domain \t key \t type \t currentHost(0/1) — mirrors exactly what
# macos/defaults.sh and macos/accent-color.sh write.
cat > "$BACKUP_DIR/defaults-keys.tsv" <<'EOF'
com.apple.dock	autohide	bool	0
com.apple.dock	autohide-delay	float	0
com.apple.dock	autohide-time-modifier	float	0
com.apple.dock	launchanim	bool	0
com.apple.dock	tilesize	int	0
com.apple.dock	show-recents	bool	0
com.apple.dock	mineffect	string	0
com.apple.dock	static-only	bool	0
NSGlobalDomain	_HIHideMenuBar	bool	0
com.apple.finder	ShowPathbar	bool	0
com.apple.finder	FXPreferredViewStyle	string	0
com.apple.finder	FXEnableExtensionChangeWarning	bool	0
com.apple.desktopservices	DSDontWriteNetworkStores	bool	0
com.apple.desktopservices	DSDontWriteUSBStores	bool	0
NSGlobalDomain	KeyRepeat	int	0
NSGlobalDomain	InitialKeyRepeat	int	0
NSGlobalDomain	ApplePressAndHoldEnabled	bool	0
com.apple.AppleMultitouchTrackpad	Clicking	bool	0
NSGlobalDomain	com.apple.mouse.tapBehavior	int	1
com.apple.universalaccess	reduceMotion	bool	0
NSGlobalDomain	NSWindowResizeTime	float	0
NSGlobalDomain	NSAutomaticWindowAnimationsEnabled	bool	0
com.apple.screencapture	location	string	0
com.apple.screencapture	disable-shadow	bool	0
com.apple.screencapture	type	string	0
NSGlobalDomain	AppleAccentColor	int	0
NSGlobalDomain	AppleHighlightColor	string	0
EOF

: > "$BACKUP_DIR/defaults-values.tsv"
while IFS=$'\t' read -r domain key type currenthost; do
  [ -z "$domain" ] && continue
  if [ "$currenthost" = "1" ]; then
    if value="$(defaults -currentHost read "$domain" "$key" 2>/dev/null)"; then
      status="SET"
    else
      status="UNSET"; value=""
    fi
  else
    if value="$(defaults read "$domain" "$key" 2>/dev/null)"; then
      status="SET"
    else
      status="UNSET"; value=""
    fi
  fi
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$domain" "$key" "$type" "$currenthost" "$status" "$value" >> "$BACKUP_DIR/defaults-values.tsv"
done < "$BACKUP_DIR/defaults-keys.tsv"
rm "$BACKUP_DIR/defaults-keys.tsv"

echo "  -> desktop wallpaper"
osascript -e 'tell application "System Events" to get picture of desktop 1' > "$BACKUP_DIR/wallpaper.txt" 2>/dev/null || true

echo "  -> default browser"
if ! command -v defaultbrowser >/dev/null && command -v brew >/dev/null; then
  brew install defaultbrowser >/dev/null 2>&1 || true
fi
if command -v defaultbrowser >/dev/null; then
  defaultbrowser 2>/dev/null | awk '/^\*/{print $2}' > "$BACKUP_DIR/default-browser.txt" || true
fi

echo "  -> installed Homebrew packages (for later diffing, not auto-restored)"
if command -v brew >/dev/null; then
  brew list --formula 2>/dev/null | sort > "$BACKUP_DIR/brew-formulae-before.txt"
  brew list --cask 2>/dev/null | sort > "$BACKUP_DIR/brew-casks-before.txt"
fi

ln -sfn "$BACKUP_DIR" "$HOME/.workstation-backup-latest"

echo ""
echo "==> Snapshot complete: $BACKUP_DIR"
echo "    (also linked as ~/.workstation-backup-latest)"
echo "Run scripts/restore.sh any time after ./install.sh to put this back."
