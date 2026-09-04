# Maccy — clipboard history

Mirrors Omarchy's Super+V clipboard history. Maccy has no config file (its
prefs live in macOS `UserDefaults`, not a dotfile), so this is the one
manual, one-time GUI step in the whole setup:

1. Open Maccy → Preferences → General.
2. Set the hotkey to **Hyper+V** (hold Caps Lock, then press V). The
   shortcut recorder accepts it as an ordinary 4-modifier chord.
3. Optional, to match Omarchy's minimalism: History size → 50, disable
   "Paste automatically."

`scripts/bootstrap.sh` installs and launches Maccy; it does not (and
cannot) set this hotkey for you.
