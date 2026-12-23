#!/bin/bash
# Master + stack layout for AeroSpace (AeroSpace has no built-in one).
#
#   1-2 windows : side by side (AeroSpace default)
#   3+ windows  : one "master" window on the left half,
#                 every other window stacked top-to-bottom on the right half
#
# Run from aerospace.toml's on-window-detected callback (AEROSPACE_WINDOW_ID
# is the new window, which always goes to the stack) and from alt-m to
# re-apply by hand (e.g. after closing the master window).

AS=/opt/homebrew/bin/aerospace

# One rebuild at a time: several windows can be detected at once.
lock=/tmp/aerospace-master-stack.lock
for _ in $(seq 50); do mkdir "$lock" 2>/dev/null && break; sleep 0.05; done
trap 'rmdir "$lock" 2>/dev/null' EXIT

new="${AEROSPACE_WINDOW_ID:-}"

# Workspace to lay out: the new window's, else the focused one.
if [ -n "$new" ]; then
  ws=$($AS list-windows --all --format '%{window-id} %{workspace}' | awk -v id="$new" '$1==id {print $2}')
else
  ws=$($AS list-workspaces --focused)
fi
[ -n "$ws" ] || exit 0

# Tiling windows on that workspace, with their parent container layout.
lines=$($AS list-windows --workspace "$ws" --format '%{window-id} %{window-layout}' | grep -v ' floating$')
n=$(printf '%s\n' "$lines" | grep -c .)
[ "$n" -ge 3 ] || exit 0

# Keep the current master: a window already directly in the horizontal root.
# The new window never becomes master.
master=$(printf '%s\n' "$lines" | awk -v id="$new" '$1!=id && $2=="h_tiles" {print $1; exit}')
[ -n "$master" ] || master=$(printf '%s\n' "$lines" | awk -v id="$new" '$1!=id {print $1; exit}')
others=$(printf '%s\n' "$lines" | awk -v m="$master" -v id="$new" '$1!=m && $1!=id {print $1}')
[ -n "$new" ] && others="$others"$'\n'"$new"   # new window lands at the bottom of the stack

move_right_max() { # push a window to the right edge of the workspace
  for _ in $(seq 30); do
    $AS move --window-id "$1" --boundaries workspace --boundaries-action fail right 2>/dev/null || break
  done
}

$AS flatten-workspace-tree --workspace "$ws"
$AS layout --window-id "$master" h_tiles >/dev/null 2>&1

# Master to the far left.
for _ in $(seq 30); do
  $AS move --window-id "$master" --boundaries workspace --boundaries-action fail left 2>/dev/null || break
done

# Stack: push each window to the right edge, then join it with its left
# neighbour. The 2nd window creates the vertical stack container (join-with
# makes one of the opposite orientation); later ones are moved into it.
i=0
while read -r w; do
  [ -n "$w" ] || continue
  i=$((i + 1))
  move_right_max "$w"
  [ "$i" -ge 2 ] && $AS join-with --window-id "$w" left
done <<< "$others"

# Give focus back to the new window.
[ -n "$new" ] && $AS focus --window-id "$new"
exit 0
