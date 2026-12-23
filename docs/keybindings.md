# Keybinding cheat sheet

This reflects the actual bindings in `config/aerospace/aerospace.toml` and
`config/karabiner/karabiner.json` — both imported as-is from the working
setup already on this laptop, not invented for this repo. If you edit
either file, update this table too; nothing here is generated.

## AeroSpace — main mode (Option/Alt key)

| Binding         | Action                                              |
|-----------------|------------------------------------------------------|
| Alt+T           | Open Alacritty                                       |
| Alt+B           | Open Firefox                                         |
| Alt+W           | Open Obsidian                                        |
| Alt+F           | Toggle fullscreen                                     |
| Alt+H/J/K/L     | Focus window left/down/up/right                       |
| Alt+Shift+H/J/K/L | Move window left/down/up/right                      |
| Alt+Y           | Focus right, join it downward, tile horizontally (custom) |
| Alt+M           | Re-apply master + stack layout (3+ windows auto-tile this way: one left half, rest stacked right) |
| Alt+/           | Tiles layout (horizontal/vertical)                    |
| Alt+,           | Accordion layout                                      |
| Alt+Shift+Minus / Alt+Shift+Equal | Resize (smart -50 / +50)          |
| Alt+1..9        | Switch to workspace N                                 |
| Alt+Shift+1..9  | Move focused window to workspace N                    |
| Alt+Tab         | Toggle last two workspaces                             |
| Alt+Shift+Tab   | Move current workspace to next monitor                 |
| Alt+Shift+;     | Enter service mode                                     |

Workspaces 1–8 are pinned to the `main` monitor, workspace 9 to `secondary`
(`[workspace-to-monitor-force-assignment]` in `aerospace.toml`).

## AeroSpace — service mode

Entered with `Alt+Shift+;`; each binding returns to main mode afterward.

| Binding           | Action                                    |
|-------------------|--------------------------------------------|
| Esc               | Reload config                              |
| R                 | Flatten workspace tree (reset layout)      |
| F                 | Toggle floating/tiling for focused window  |
| Backspace         | Close all windows but the current one      |
| Alt+Shift+H/J/K/L | Join focused window left/down/up/right     |

## Karabiner — Caps Lock

Caps Lock is remapped to a Hyper key: held, it sends Cmd+Ctrl+Option+Shift;
tapped alone, it sends Escape (handy in Vim/nvim, and means Caps Lock is
never just dead weight). AeroSpace doesn't use Hyper for anything (it's all
plain Alt, above), so it's free for global app hotkeys:

| Binding    | Suggested use                          |
|------------|------------------------------------------|
| Hyper+Space | Raycast (set in Raycast's own prefs)     |
| Hyper+V     | Maccy clipboard history (set in Maccy's own prefs) |
