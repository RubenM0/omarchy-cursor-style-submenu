new_home
add_theme "Korkhon 2.0"
mkdir -p "$HOME/.local/bin" "$(dirname "$(menu_file)")"
for name in set menu current size speed; do
  touch "$HOME/.local/bin/omarchy-cursor-$name"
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
check "Cursor sits under Appearance" contains "$(menu_file)" '"appearance.cursor":'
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
