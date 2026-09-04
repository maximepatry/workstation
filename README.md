# workstation

Configuration-as-code for a MacBook Air M2 that behaves like
[Omarchy](https://omarchy.net/) ([omarchy-iso](https://github.com/omacom-io/omarchy-iso)):
Hyprland-grade tiling window management and a keyboard-first workflow.

Two kinds of config live side by side here, and the README says which is
which:

- **Imported as-is** — aerospace, karabiner, alacritty, nvim,
  btop, git, htop, zed. This machine already had a real, tuned setup for
  these; this repo versions it, it doesn't replace it.
- **Designed for Omarchy parity** — tmux, starship, zsh, maccy. Nothing
  pre-existing to import, so these were built from scratch to match
  Omarchy's tool choices.

[mise](https://mise.jdx.dev/dotfiles.html) applies every entry — see
`mise.toml`. Omarchy is a full Linux distro (Arch + Hyprland) with root
access to the compositor; macOS gives no such access, so the *behavior* is
rebuilt on top of the closest user-space tool for each job, and the handful
of things macOS requires you to click through by hand (Accessibility
permissions, a couple of app hotkeys with no config file) are called out
below rather than glossed over.

## Component mapping

| Omarchy                | This repo                          | Source                     |
|--------------------------|-------------------------------------|-----------------------------|
| Hyprland                 | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | imported |
| (Hyprland border/glow)   | [JankyBorders](https://github.com/FelixKratz/JankyBorders), launched inline by `aerospace.toml` | imported |
| Walker                   | [Raycast](https://raycast.com)      | manual step, no config file |
| Super key                | Caps Lock → Hyper-ish chord via [Karabiner-Elements](https://karabiner-elements.pqrs.org/) | imported |
| Alacritty + tmux         | Alacritty (imported, recolored to Braun) + tmux (designed) | mixed |
| zsh + starship + zoxide  | zsh + starship + zoxide             | designed |
| Neovim + LazyVim         | Neovim + LazyVim                    | imported |
| pacman/paru manifest     | `Brewfile`                          | designed |
| Super+V clipboard        | [Maccy](https://maccy.app)          | manual step, no config file |
| (browser, unspecified)   | [Firefox](https://www.mozilla.org/firefox/), set as system default via `defaultbrowser` | designed |

Also installed, no Omarchy equivalent: [herdr](https://herdr.dev/) — keeps
Claude Code / Codex / Cursor terminal sessions running in the background
across restarts, runs as a `brew services` daemon. And btop/git/htop/[Zed](https://zed.dev),
which just have real configs worth versioning — Zed's, notably, is now
recolored to Braun Dark/Light with automatic switching (see below).

Full keybinding cheat sheet (reflects the actual AeroSpace and Karabiner
bindings, not an idealized Omarchy mapping):
**[docs/keybindings.md](docs/keybindings.md)**.

`theme/palette.md` ("Braun") is applied to tmux, starship, Alacritty, Zed,
btop, nvim, htop, and the macOS accent color — extracted from
`theme/wallpapers/` (8 Dieter Rams / Braun–style wallpapers), not
hand-picked to taste. Zed gets both the dark and light variant, via
`"theme": {"mode": "system", ...}`, so it actually follows macOS's
Appearance setting; everything else just hardcodes Braun Dark. htop is the
one exception that isn't really Braun — it has no custom-hex support, so
it gets the closest of its 8 fixed built-in schemes instead; `theme/palette.md`
says so plainly rather than pretending otherwise. `macos/wallpaper.sh` sets
one of the source wallpapers as the desktop picture.

## Layout

```
Brewfile              # package manifest (brew bundle)
mise.toml              # [dotfiles] — maps every config/* path to its $HOME target
install.sh            # entry point -> scripts/bootstrap.sh
config/
  aerospace/           # imported — tiling WM
  karabiner/            # imported — Caps Lock remap
  alacritty/             # imported, recolored to Braun — terminal
  nvim/                   # imported, recolored to Braun — colors/braun.lua + lua/plugins/colorscheme.lua
  zed/                      # imported, recolored to Braun (+ custom theme family in zed/themes/)
  btop/                      # imported, recolored to Braun — themes/braun-dark.theme
  git/                        # imported — misc tool config
  htop/                        # imported — closest built-in scheme, not truly Braun (no custom-hex support)
  tmux/                          # designed — terminal multiplexer
  starship/                       # designed — shell prompt
  zsh/                             # designed — shell config, sourced from ~/.zshrc
  maccy/                            # manual-step notes (no config file exists)
macos/
  defaults.sh            # system prefs: dock autohide, fast keys, reduce motion
  wallpaper.sh              # sets the desktop picture from theme/wallpapers/
  accent-color.sh             # sets the system accent/highlight color to Braun orange
scripts/
  bootstrap.sh          # snapshot + brew bundle + mise dotfiles apply + macOS defaults + wallpaper/accent color
  snapshot.sh             # captures pre-install state; bootstrap.sh runs this automatically first
  restore.sh                # puts everything snapshot.sh captured back — see Uninstall below
docs/keybindings.md    # full binding cheat sheet
theme/
  palette.md              # Braun Dark + Braun Light, extracted from the wallpapers below
  wallpapers/               # the 8 source PNGs (Dieter Rams / Braun style)
```

## Install

```sh
git clone <this repo> ~/projects/workstation   # already here if you're reading this in place
cd ~/projects/workstation
./install.sh
```

`install.sh` is idempotent — re-run it after editing the `Brewfile` or
`mise.toml`, or after pulling changes. mise refuses to replace a real file
or directory it doesn't already manage rather than overwriting it silently;
see `mise bootstrap dotfiles apply --force` in `mise.toml`'s comments if you
ever need to reclaim a path by hand.

### Manual steps (macOS won't let these be scripted)

1. **System Settings → Privacy & Security → Accessibility**: enable
   AeroSpace and Karabiner-Elements.
2. Log out/in once so Karabiner's remap and the menu-bar/reduce-motion
   defaults fully apply.
3. Open **Maccy** → set its hotkey to Hyper+V (see `config/maccy/README.md`).
4. Open **Raycast** → complete onboarding → set its hotkey to Hyper+Space.
5. Launch **AeroSpace** once from `/Applications` so it shows up in the menu
   bar and starts tiling.
6. If macOS pops a dialog to confirm Firefox as the default browser, click
   "Use Firefox."
7. Check System Settings → Appearance → Accent color landed on Orange —
   that mapping isn't in Apple's public docs, worth a one-time glance (see
   `macos/accent-color.sh`).

`scripts/bootstrap.sh` prints this same list at the end of the run.

## Uninstall — put the MacBook back exactly as it was

```sh
scripts/restore.sh
```

`bootstrap.sh` automatically runs `scripts/snapshot.sh` as its very first
step, before touching anything — so every `./install.sh` run has a
snapshot to undo, without you having to remember to make one. `restore.sh`
reverses it:

1. `mise bootstrap dotfiles unapply` — removes this repo's symlinks and the
   `~/.zshrc` block.
2. Restores every real file/directory the snapshot captured (`~/.config/aerospace`,
   `alacritty.toml`, `nvim`, `btop.conf`, `git/ignore`,
   `htoprc`, `zed/settings.json`) to its exact pre-install content — paths
   that didn't exist before install.sh (tmux, starship, the new Zed/btop
   theme files) are simply left removed, which is the correct "before" state.
3. Restores `~/.zshrc` verbatim, or removes it if it didn't exist before.
4. Restores every macOS default `macos/defaults.sh` and `accent-color.sh`
   touched (dock, Finder, keyboard, trackpad, screencapture, accent color)
   to its captured value, or deletes the key if it was never set.
5. Restores the original desktop wallpaper and default browser.

What it deliberately does **not** do: uninstall Homebrew packages.
Removing packages is riskier to automate than files or `defaults` writes,
so `restore.sh` instead diffs `brew list` against the pre-install snapshot
and prints exactly what got installed since, for you to `brew uninstall`
by hand if you want them gone too.

Snapshots live in `~/.workstation-backup-<timestamp>/` (outside the repo,
since they can contain personal config content that has no business in
version control) with `~/.workstation-backup-latest` always pointing at
the newest one. `restore.sh` uses the latest by default, or pass a specific
snapshot directory as its one argument. Run `scripts/snapshot.sh` by hand
any time you want a fresh restore point without re-running the whole
install (e.g. after manually tuning something you'd want back exactly as-is).

## Editing a dotfile

Edit the file under `config/`, not the symlink target in `$HOME` — they're
the same inode, so either works, but editing under `config/` keeps you
honest about committing the change. To pull a change made through an app's
own UI (e.g. you tweaked `alacritty.toml` by hand) back into the repo:

```sh
$EDITOR ~/.config/alacritty/alacritty.toml
cd ~/projects/workstation && mise bootstrap dotfiles add ~/.config/alacritty/alacritty.toml
```

Check what's in and out of sync any time with:

```sh
cd ~/projects/workstation && mise bootstrap dotfiles status
```

## Philosophy

Omarchy's stated goal is "less friction, more flow": one opinionated,
pre-made default per decision, animations kept under 200ms, nothing to
configure before it's useful. This repo follows the same rules, adjusted
for the fact that this laptop already had real, working configs for half
these tools:

- **Version what's real before designing something new.** aerospace,
  karabiner, alacritty, and nvim were imported verbatim from the
  live setup, not reinvented to match a Linux distro's opinions.
- **Retheme deliberately, not by default.** `theme/palette.md` now governs
  tmux, starship, Alacritty, Zed, btop, nvim, htop, and the
  macOS accent color — every one of them because it was explicitly asked
  for, not assumed. Say the word for anything still on its original theme.
- **Say so when a tool can't actually do it.** htop has no custom-hex
  theming, full stop — `config/htop/htoprc` picks the closest of its 8
  built-in schemes and `theme/palette.md` states plainly that it isn't
  really Braun, rather than the file quietly pretending it is.
- **Config-as-code means plain files.** No templating layer, no generator —
  mise symlinks files verbatim (or copies/renders where a mode says so) so
  `git diff` always shows the real config.
- **Hyper key, not Cmd, for anything without a home yet.** Caps Lock's
  chord is free for Raycast/Maccy precisely because AeroSpace already
  claimed plain Alt — no reason to make two things fight over one modifier.
