# Package manifest — the macOS equivalent of Omarchy's pacman/paru package
# list. `brew bundle` reads this file top to bottom.

tap "FelixKratz/formulae"   # borders

# --- Dotfiles management ---
brew "mise"  # applies mise.toml's [dotfiles] section — see mise.toml

# --- Window management / "Super key" ---
cask "nikitabobko/tap/aerospace"  # tiling WM (Hyprland equivalent)
cask "karabiner-elements"         # Caps Lock -> Hyper-ish key remap
brew "FelixKratz/formulae/borders"     # focused-window border (JankyBorders, launched by aerospace.toml itself)
cask "raycast"                    # app launcher (Walker equivalent)
cask "maccy"                      # clipboard history

# --- Browser ---
cask "firefox"
brew "defaultbrowser"          # CLI to set Firefox as the system default

# --- Terminal / shell ---
cask "alacritty"
brew "tmux"
brew "starship"
brew "zoxide"
brew "neovim"
brew "ripgrep"     # required by LazyVim/telescope
brew "fd"          # required by LazyVim/telescope
brew "fzf"

# --- Fonts ---
cask "font-fira-code"  # what alacritty.toml actually uses

# --- Nice-to-haves matching Omarchy's default toolset ---
brew "bat"
brew "eza"
brew "btop"
brew "git"
brew "gh"

# --- AI agent tooling ---
brew "herdr"  # keeps coding-agent terminals (Claude Code, Codex, ...) alive across restarts
