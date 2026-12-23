set -euo pipefail
source "$(dirname "$0")/common.sh"

start() {
  new_home
  icons="$HOME/.local/share/icons"
  state="$HOME/.local/state"
  add_theme Base
  mkdir -p "$HOME/.config/hypr"
  "$ROOT/install.sh" >/dev/null
}
theme_is() { [[ $(cursor-style-current) == "$1" ]]; }

start
add_theme "It's \"odd\""
cursor-style-set "It's \"odd\"" >/dev/null
check "a name with quotes is read back" theme_is "It's \"odd\""

add_theme $'Bad\ngtk-enable-animations=false'
refuses_newline() { ! cursor-style-set $'Bad\ngtk-enable-animations=false' 2>/dev/null; }
check "a name with a line break is refused" refuses_newline

add_theme cursor-style-scaled-Mine-24
cursor-style-set cursor-style-scaled-Mine-24 >/dev/null
check "a theme that only looks like a scaled copy keeps its name" theme_is cursor-style-scaled-Mine-24
cursor-style-set Base >/dev/null
check "a theme that only looks like a scaled copy is not deleted" test -f "$icons/cursor-style-scaled-Mine-24/cursors/left_ptr"

printf 'hl.env("XCURSOR_SIZE", "24"); hl.env("OTHER", "kept")\nhl.env("XCURSOR_SIZE", "32")\n' >"$HOME/.config/hypr/hyprland.lua"
cursor-style-set Base >/dev/null
check "other settings on an old cursor line are kept" contains "$HOME/.config/hypr/hyprland.lua" '"OTHER", "kept"'
check "a plain old cursor line is removed" lacks "$HOME/.config/hypr/hyprland.lua" '"32"'

echo KEEP >"$HOME/data"
ln -s "$HOME/data" "$state/cursor-style/env.tmp"
cursor-style-set Base >/dev/null
check "a planted temporary link is not followed" contains "$HOME/data" KEEP

rm "$state/cursor-style/lock"
ln -s "$HOME/data" "$state/cursor-style/lock"
cursor-style-set Base >/dev/null
check "a link in place of the lock does not empty its file" contains "$HOME/data" KEEP
rm "$state/cursor-style/lock"

add_theme Other
rm "$HOME/.config/gtk-4.0/settings.ini"
mkdir "$HOME/.config/gtk-4.0/settings.ini"
fails_to_save() { ! cursor-style-set Other >/dev/null 2>&1; }
check "a settings file that cannot be written is reported" fails_to_save
check "a failed save keeps the current theme" theme_is Base
check "a failed save undoes the files already written" lacks "$state/omarchy/toggles/hypr/cursor.lua" Other
check "a failed save leaves the login theme alone" lacks "$state/cursor-style/env" Other
rmdir "$HOME/.config/gtk-4.0/settings.ini"

gtk3="$HOME/.config/gtk-3.0/settings.ini"
ln -s "$gtk3" "$HOME/.config/gtk-4.0/settings.ini"
chmod u-w "$state/cursor-style"
fails_to_save
check "a failed save restores GTK settings shared through a link" lacks "$gtk3" Other
ln -sf "$HOME/missing" "$HOME/.config/gtk-4.0/settings.ini"
fails_to_save
check "a failed save keeps a link to a missing file" test -L "$HOME/.config/gtk-4.0/settings.ini" -a ! -e "$HOME/missing"
chmod u+w "$state/cursor-style"
rm "$HOME/.config/gtk-4.0/settings.ini"

cursor-style-set Base >/dev/null
stub hyprctl '[[ $1 != setcursor ]]'
check "a switch Hyprland rejects is reported" fails_to_save
check "a switch Hyprland rejects is not saved for login" contains "$state/cursor-style/env" "'Base'"
stub hyprctl 'echo "hyprctl $*" >>"$HOME/calls"'

printf '[Settings]\nname=a\u2028gtk-cursor-theme-name=b\n' >"$HOME/.config/gtk-3.0/settings.ini"
cursor-style-set Base >/dev/null
check "an unusual line separator in settings.ini is kept" contains "$HOME/.config/gtk-3.0/settings.ini" $'a\u2028gtk-cursor-theme-name=b'

mkdir "$HOME/dotfiles"
printf 'old = 1\n' >"$HOME/dotfiles/input.lua"
ln -s "$HOME/dotfiles/input.lua" "$HOME/.config/hypr/input.lua"
cursor-style-set --speed 0.5
check "a linked input.lua stays a link" test -L "$HOME/.config/hypr/input.lua"
check "a linked input.lua is updated" contains "$HOME/dotfiles/input.lua" "sensitivity = 0.5"
rm "$HOME/calls"
cursor-style-set --speed 0
check "resetting the speed lets the user's own setting apply" lacks "$HOME/calls" "sensitivity"

printf '%s\n' '-- BEGIN omarchy-cursor-set pointer speed' 'mine = 1' >"$HOME/dotfiles/input.lua"
cursor-style-set --speed 0.5
cursor-style-set --speed 0
check "settings after a half-removed speed block are kept" contains "$HOME/dotfiles/input.lua" "mine = 1"

echo '-- END omarchy-cursor-set pointer speed' >"$HOME/dotfiles/input.lua"
cursor-style-set --speed 0.5
cursor-style-set --speed 0
check "a stray end marker does not keep the speed" lacks "$HOME/dotfiles/input.lua" "sensitivity"

python3 -c 'print("--" + "x" * 20000)' >"$HOME/dotfiles/input.lua"
cp "$HOME/dotfiles/input.lua" "$HOME/original"
(ulimit -f 8; cursor-style-save speed 0.5) >/dev/null 2>&1 || true
check "a full disk does not cut input.lua short" cmp "$HOME/original" "$HOME/dotfiles/input.lua"

mkdir "$HOME/planted"
echo 'raise SystemExit("planted code ran")' >"$HOME/planted/json.py"
from_planted_folder() { (cd "$HOME/planted" && cursor-style-speed && cursor-style-set Base) >/dev/null 2>&1; }
check "Python files in the current folder are not run" from_planted_folder

stub dbus-update-activation-environment 'exit 127'
cursor-style-set --size 48 >/dev/null 2>&1
check "a missing D-Bus tool does not stop the switch" contains "$state/cursor-style/env" "XCURSOR_SIZE='48'"

start
cursor-style-set Base >/dev/null
mkfifo "$HOME/ready" "$HOME/go"
stub dbus-update-activation-environment 'if [[ $XCURSOR_SIZE == 48 ]]; then echo >"$HOME/ready"; read -r _ <"$HOME/go"; fi'
cursor-style-set --size 48 >/dev/null &
first=$!
read -r _ <"$HOME/ready"
cursor-style-set --size 96 >/dev/null &
second=$!
timeout 2 tail --pid="$second" -f /dev/null || true
echo >"$HOME/go"
wait "$first" "$second"
stub dbus-update-activation-environment 'exit 0'
applied=$(<"$HOME/gsettings-cursor-theme")
check "the last of two overlapping switches wins" contains "$state/cursor-style/env" "XCURSOR_SIZE='96'"
check "overlapping switches keep the theme in use" test -f "$icons/${applied//\'/}/cursors/left_ptr"

finish
