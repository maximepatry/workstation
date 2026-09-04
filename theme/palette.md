# Palette — "Braun"

Replaces the earlier invented "Forest at Dusk" palette. Both the dark and
light palettes below were extracted directly from `theme/wallpapers/` (8
Dieter Rams / Braun–style wallpapers, `~/Downloads/braun_wallpapers`) —
neutrals sampled from each wallpaper's actual background fill, accents
sampled as the highest-saturation colors recurring across multiple
wallpapers (quantize + HSV-filter each PNG, keep hues with saturation
≥ 0.25 appearing at ≥ 0.02% of pixels). Nothing here is hand-picked to
taste; it's what's actually in the images.

Used by:

| Config | Mode(s) | How |
|---|---|---|
| `config/tmux/tmux.conf` | Dark only | hex values hardcoded inline |
| `config/starship/starship.toml` | Dark only | hex values hardcoded inline |
| `config/alacritty/alacritty.toml` | Dark only | `[colors]` block, replaces the old `tokyo_night` import |
| `config/zed/themes/braun.json` + `settings.json` | Dark + Light | custom Zed theme family, `"theme": {"mode": "system", ...}` — follows macOS Appearance |
| `config/btop/themes/braun-dark.theme` + `btop.conf` | Dark only | `theme[key]="#hex"` file, `color_theme = "braun-dark"` |
| `config/nvim/colors/braun.lua` + `lua/plugins/colorscheme.lua` | Dark only | native `colors/*.lua` colorscheme, ~90 highlight groups |
| `config/htop/htoprc` (`color_scheme=5`, Black Night) | — | **not actually Braun** — htop has no custom-hex support, this is the closest of its 8 fixed built-in schemes |
| macOS accent/highlight color (`macos/accent-color.sh`) | — | `defaults write NSGlobalDomain AppleAccentColor/AppleHighlightColor`, orange |

Every one of these was generated from the same token table below (a Python
script for btop/nvim/Zed, so the hex values can't drift between
files) — see "Generation" at the bottom for how to regenerate after a
palette change.

## Accents (shared between dark and light)

Braun's real accent colors don't change between light and dark contexts —
the brand uses the same reds and oranges on cream packaging and on black
control panels alike — so neither does this palette.

| Token       | Hex        | Source wallpaper(s)      | Role                        |
|-------------|------------|----------------------------|------------------------------|
| `green`     | `#27923d`  | BRAUN-08                   | primary accent — active/success |
| `orange`    | `#ed7d05`  | BRAUN-04, BRAUN-05         | secondary accent — directory/info |
| `gold`      | `#f1b73a`  | BRAUN-06                   | warning                       |
| `red`       | `#bf1a1a`  | BRAUN-05                   | error                          |
| `vermilion` | `#ed3e1b`  | BRAUN-04, BRAUN-05, BRAUN-08 | special — tmux session name |

## Dark ("Braun Dark")

| Token     | Hex        | Source                              | Used for              |
|-----------|------------|----------------------------------------|-------------------------|
| `base`    | `#2a2626`  | BRAUN-03, BRAUN-08 background          | terminal/bar background |
| `surface` | `#363130`  | interpolated, one step up from `base`  | (reserved)               |
| `overlay` | `#4a4340`  | interpolated                           | tmux inactive pane border |
| `text`    | `#f6f6f0`  | BRAUN-03 foreground dots               | primary foreground       |
| `muted`   | `#948c86`  | interpolated between `overlay`/`text`  | tmux inactive window, starship comments |

## Light ("Braun Light")

| Token     | Hex        | Source                              | Used for              |
|-----------|------------|----------------------------------------|-------------------------|
| `base`    | `#deded8`  | BRAUN-01/02/04/05/06/07 background (the dominant fill in 6 of 8 wallpapers) | terminal/bar background |
| `surface` | `#d3d3cb`  | interpolated, one step down from `base`| (reserved)               |
| `overlay` | `#c3c2ba`  | interpolated                           | tmux inactive pane border |
| `text`    | `#2a2626`  | mirrors dark palette's `base`          | primary foreground       |
| `muted`   | `#726c66`  | interpolated between `overlay`/`text`  | tmux inactive window, starship comments |

Everything except Zed applies **Braun Dark** unconditionally — tmux,
starship, and Alacritty have no live light/dark switch wired up, so their
configs just hardcode the dark hex values. Zed is the exception: its
`"theme": {"mode": "system", ...}` setting follows macOS's actual
Appearance setting, which is why Braun Light exists as a fully worked-out
theme (`config/zed/themes/braun.json`) rather than just a documented table.

### blue/cyan have no source

Braun's real palette is warm-only — no blue or cyan appears in any of the
8 wallpapers. Where a 16-color terminal palette needs those slots
(Alacritty's `[colors.normal]`/`[colors.bright]`, Zed's `terminal.ansi.*`),
`muted` stands in for blue and `orange` stands in for cyan, rather than
inventing a hue that isn't actually in the source material.

## Wallpaper

`macos/wallpaper.sh` sets the desktop picture to `theme/wallpapers/BRAUN-01.png`
(the dot-grid "As little design as possible" one) — see that script to pick
a different one of the 8.

## What still doesn't use it

- **htop** — genuinely can't, by design (see table above). If htop ever
  grows custom-theme support, revisit; until then `color_scheme=5` is the
  ceiling.
- **macOS system chrome beyond accent color** (window title bars, menu bar
  tint, dialog buttons) — macOS doesn't expose those as user-settable
  colors at all, accent/highlight color is the entire surface area
  Apple provides.
- **Raycast, Maccy** — GUI-preferences apps with no theme config file to
  version (same reason they only get a manual keybinding step, not a
  dotfile entry).

## Generation

btop/nvim/Zed were generated by two throwaway Python scripts
(not kept in the repo — they're a few dozen lines each, mapping the token
table below straight into each tool's file format, including the
lighten/darken math for gradient stops and terminal bright/dim variants).
If you change a hex value here, the fastest correct path is to regenerate
rather than hand-edit four files and risk drift:

1. Update the token table below.
2. Rebuild the same mapping used originally: neutrals map 1:1; accents map
   green=success, orange=primary/info, gold=warning, red=error,
   vermilion=keyword/special (this exact mapping is what's encoded in
   `config/nvim/colors/braun.lua` and `config/zed/themes/braun.json` — read
   either as the reference if you need the full field-by-field assignment).
3. Grep `config/tmux/tmux.conf`, `config/starship/starship.toml`,
   `config/alacritty/alacritty.toml`, `config/zed/themes/braun.json`,
   `config/btop/themes/braun-dark.theme`,
   and `config/nvim/colors/braun.lua` for the old hex values to confirm
   nothing was missed.
