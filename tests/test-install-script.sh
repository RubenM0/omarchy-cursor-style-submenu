set -euo pipefail
source "$(dirname "$0")/common.sh"

new_home
add_theme "Korkhon 2.0"
mkdir -p "$HOME/.local/bin" "$(dirname "$(menu_file)")"
printf '#!/bin/bash\n# Apply an Xcursor theme or size and keep it across login.\n' >"$HOME/.local/bin/omarchy-cursor-set"
printf '#!/usr/bin/env python3\n"""Build the Style > Cursor menu from cursor themes installed on this machine.\n"""\n' >"$HOME/.local/bin/omarchy-cursor-menu"
for name in current size speed; do
  ln -s omarchy-cursor-set "$HOME/.local/bin/omarchy-cursor-$name"
done
cat >"$(menu_file)" <<'JSON'
{
  "personal": {"label":"Personal"},
  "style.cursor.old": {"action":"omarchy-cursor-set old"}
}
JSON

"$ROOT/install.sh" >/dev/null

no_old_commands() { ! compgen -G "$HOME/.local/bin/omarchy-cursor-*" >/dev/null; }
check "installer removes the old command names" no_old_commands
check "installer keeps unrelated menu rows" contains "$(menu_file)" '"personal": {"label":"Personal"}'
check "menu rows call the new commands" contains "$(menu_file)" "cursor-style-set 'Korkhon 2.0'"
check "Cursor Style sits under Appearance" contains "$(menu_file)" '"appearance.cursor": {"icon":"󰇀", "label":"Cursor Style"'
check "rows under the old Style parent are removed" lacks "$(menu_file)" '"style.cursor'
check "menu rows drop the old commands" lacks "$(menu_file)" "omarchy-cursor-"

cursor-style-set "Korkhon 2.0" >/dev/null
theme_is() { [[ $(cursor-style-current) == "$1" ]]; }
size_is() { [[ $(cursor-style-size) == "$1" ]]; }
check "a picked theme becomes current" theme_is "Korkhon 2.0"
cursor-style-set --size 48 >/dev/null
check "a picked size becomes current" size_is 48
check "the choice is saved for login" contains "$HOME/.local/state/omarchy/toggles/hypr/cursor.lua" '"XCURSOR_SIZE", "48"'

mkdir -p "$HOME/.config/hypr"
cat >"$HOME/.config/hypr/input.lua" <<'LUA'
-- mine

-- BEGIN omarchy-cursor-set pointer speed
old
-- END omarchy-cursor-set pointer speed
LUA
cursor-style-set --speed 0
check "a speed block written by an older version is still found" lacks "$HOME/.config/hypr/input.lua" "pointer speed"
check "the rest of input.lua is kept" contains "$HOME/.config/hypr/input.lua" "-- mine"

new_home
mkdir -p "$HOME/.local/bin"
echo "# Apply an Xcursor theme of my own" >"$HOME/.local/bin/omarchy-cursor-set"
echo mine >"$HOME/.local/bin/omarchy-cursor-menu"
echo mine >"$HOME/.local/bin/omarchy-cursor-size"
echo KEEP >"$HOME/data"
echo 'export FIRST=1' >"$HOME/.profile"
ln -s "$HOME/data" "$HOME/.profile.cursor-style.bak"
"$ROOT/install.sh" >/dev/null
check "someone else's command with an old name is kept" test -f "$HOME/.local/bin/omarchy-cursor-set" -a -f "$HOME/.local/bin/omarchy-cursor-menu" -a -f "$HOME/.local/bin/omarchy-cursor-size"
check "a backup is not written through a link" contains "$HOME/data" KEEP
rm "$HOME/.profile.cursor-style.bak"
echo 'export FIRST=1' >"$HOME/.profile"
"$ROOT/install.sh" >/dev/null
echo 'export SECOND=1' >"$HOME/.profile"
"$ROOT/install.sh" >/dev/null
check "an existing backup is not overwritten" contains "$HOME/.profile.cursor-style.bak" FIRST
backed_up_again() { grep -qs SECOND "$HOME"/.profile.cursor-style.bak.*; }
check "the newer profile gets its own backup" backed_up_again
printf 'export MINE=1\n\n# >>> cursor-style >>>\nif [ -r' >"$HOME/.profile"
"$ROOT/install.sh" >/dev/null
repaired() { bash -n "$HOME/.profile" && contains "$HOME/.profile" "<<< cursor-style <<<" && contains "$HOME/.profile" MINE; }
check "a half-written profile block is repaired" repaired

finish
