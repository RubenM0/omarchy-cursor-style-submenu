set -euo pipefail
source "$(dirname "$0")/common.sh"

start() {
  new_home
  icons="$HOME/.local/share/icons"
  add_theme Used
  add_theme "It's spare"
  "$ROOT/install.sh" >/dev/null
  cursor-style-set Used >/dev/null
  rm -f "$HOME/calls"
}
remove() {
  status=0
  output=$(cursor-style-remove "$@" 2>&1) || status=$?
}
succeeded() { ((status == 0)); }
failed_saying() { ((status != 0)) && [[ $output == *"$1"* ]]; }
says() { [[ $output == *"$1"* ]]; }
theme_is() { [[ $(cursor-style-current) == "$1" ]]; }
in_menu() { contains "$(menu_file)" "\"description\":\"$1\""; }
not_in_menu() { ! in_menu "$1"; }
rows() { [[ $(grep -c "$1" "$(menu_file)") == "$2" ]]; }
no_leftovers() { ! compgen -G "$HOME/.local/share/icons/.cursor-style-staging/*" >/dev/null && ! compgen -G "$HOME/.icons/.cursor-style-staging/*" >/dev/null; }

start
check "Remove is in the Cursor Style menu once" rows '"appearance.cursor.remove":' 1
check "Cursor Style is in the Remove menu once" rows '"remove.cursor":.*"label":"Cursor Style"' 1
remove
check "leaving the picker removes nothing" test -d "$icons/It's spare" -a -d "$icons/Used"
offers() { [[ $(sort "$HOME/picker" | paste -sd,) == "$1" ]]; }
check "only the user's own cursors are offered" offers "It's spare,Used"
echo "It's spare" >"$HOME/pick"
remove
check "the picked cursor is removed" test "$status" = 0 -a ! -e "$icons/It's spare"
check "the folder is named" says "Removed It's spare from ~/.local/share/icons/It's spare"
check "the notification names the folder" contains "$HOME/notifications" "~/.local/share/icons/It's spare"
check "the picked cursor leaves the menu" not_in_menu "It's spare"
check "other cursors stay in the menu" in_menu Used
check "removing another cursor does not switch" theme_is Used
not_applied() { [[ ! -e $HOME/calls ]] || lacks "$HOME/calls" setcursor; }
check "removing another cursor does not touch the pointer" not_applied
check "nothing is left behind" no_leftovers

cursor-style-set --size 40 >/dev/null
remove Used
check "removing the cursor in use switches to the default" theme_is default
check "the cursor in use is removed" test ! -e "$icons/Used"
no_scaled_copies() { ! compgen -G "$icons/cursor-style-scaled-*" >/dev/null; }
check "its scaled copy is removed" no_scaled_copies
check "the Remove rows disappear with the last cursor" rows '"remove.cursor":\|"appearance.cursor.remove":' 0
remove
check "having nothing to remove is explained" failed_saying "No installed cursors"

start
stub hyprctl '[[ $1 != setcursor ]]'
remove Used
check "a failed switch is reported" failed_saying "was not removed"
check "a failed switch keeps the cursor" test -f "$icons/Used/cursors/left_ptr"
echo Used >"$HOME/pick"
rm -f "$HOME/notifications"
remove
check "a failure from the menu is shown as a notification" contains "$HOME/notifications" "was not removed"
stub hyprctl 'echo "hyprctl $*" >>"$HOME/calls"'

start
mkdir "$HOME/outside"
echo KEEP >"$HOME/outside/file"
mkdir -p "$HOME/collection"
mv "$icons/It's spare" "$HOME/collection/Linked"
ln -s "$HOME/collection/Linked" "$icons/Linked"
remove Linked
check "removing a linked theme removes the link" test ! -L "$icons/Linked"
check "removing a linked theme keeps what it points to" test -f "$HOME/collection/Linked/cursors/left_ptr"

add_theme Mixed
mkdir -p "$icons/Mixed/48x48/apps"
echo icon >"$icons/Mixed/48x48/apps/app.png"
remove Mixed
check "an icon theme keeps its icons" test -f "$icons/Mixed/48x48/apps/app.png" -a ! -e "$icons/Mixed/cursors"
check "only the cursors folder is named" says "from ~/.local/share/icons/Mixed/cursors"

add_theme Holder
rm "$icons/Holder/cursors/arrow"
ln -s "$HOME/outside" "$icons/Holder/cursors/arrow"
remove Holder
check "links inside a theme are not followed" contains "$HOME/outside/file" KEEP

add_theme Locked
chmod a-w "$icons/Locked/cursors"
remove Locked
check "a read-only cursors folder is removed" test "$status" = 0 -a ! -e "$icons/Locked"
check "a read-only cursors folder leaves nothing behind" no_leftovers

add_theme Twice
mkdir -p "$HOME/.icons"
cp -r "$icons/Twice" "$HOME/.icons/Twice"
remove Twice
check "a cursor in both folders is removed from both" test ! -e "$icons/Twice" -a ! -e "$HOME/.icons/Twice"
names_both() { says "~/.local/share/icons/Twice" && says "~/.icons/Twice"; }
check "both folders are named" names_both

rm -r "$HOME/.icons"
ln -s "$icons" "$HOME/.icons"
add_theme Shared
remove Shared
check "one folder reached by two paths is removed once" succeeded
check "the shared folder is gone" test ! -e "$icons/Shared"
rm "$HOME/.icons"

for name in ../../../outside /etc .hidden -x "" $'a\nb' default cursor-style-scaled-Used-24 Missing; do
  remove -- "$name"
  check "refused: $(printf %q "$name")" test "$status" -ne 0 -a -f "$HOME/outside/file" -a -d "$icons/Used"
done
remove Adwaita
check "a system cursor is refused" failed_saying "system"

add_theme Adwaita
cursor-style-set Adwaita >/dev/null
remove Adwaita
check "a system cursor with the same name takes over" theme_is Adwaita
check "the user's copy of a system cursor is removed" test ! -e "$icons/Adwaita"

add_theme Quiet
stub omarchy-notification-send 'exit 1'
remove Quiet
check "a failed notification does not fail the removal" succeeded
stub omarchy-notification-send 'printf "%s\n" "$*" >>"$HOME/notifications"'

start
ln -s Used "$icons/Alias"
cursor-style-set Alias >/dev/null
remove Used
check "removing what the current cursor links to switches to the default" theme_is default
start
mkdir -p "$icons/Variant/cursors"
ln -s ../../Used/cursors/left_ptr "$icons/Variant/cursors/left_ptr"
cursor-style-set Variant >/dev/null
remove Used
check "removing files the current cursor borrows switches to the default" theme_is default

start
mkdir -p "$HOME/.icons"
ln -s "$icons/It's spare" "$HOME/.icons/It's spare"
remove "It's spare"
check "a link with the same name is removed too" test ! -L "$HOME/.icons/It's spare"

start
mkdir "$icons/Used/hyprcursors"
touch "$icons/Used/manifest.hl"
remove Used
check "a cursor's Hyprland version is removed with it" test ! -e "$icons/Used"

start
cp "$WORK/stubs/gsettings" "$WORK/gsettings"
stub gsettings 'exit 1'
remove Used
check "not knowing the current cursor stops the removal" failed_saying "which cursor is in use"
check "not knowing the current cursor keeps the theme" test -d "$icons/Used"
cp "$WORK/gsettings" "$WORK/stubs/gsettings"

mkdir -p "$HOME/.icons/It's spare/apps"
cp -r "$icons/It's spare/cursors" "$HOME/.icons/It's spare/"
chmod a-w "$HOME/.icons/It's spare"
remove "It's spare"
chmod u+w "$HOME/.icons/It's spare"
check "a failure in one folder is reported" failed_saying "could not be removed"
check "a failure in one folder puts the other back" test -f "$icons/It's spare/cursors/left_ptr" -a -f "$HOME/.icons/It's spare/cursors/left_ptr"
check "putting folders back leaves nothing behind" no_leftovers

mkdir -p "$HOME/.icons/.cursor-style-staging/abandoned"
cursor-style-set Used >/dev/null
check "work left in the older icons folder is removed" test ! -e "$HOME/.icons/.cursor-style-staging"

start
mkdir -p "$icons/Used/apps"
echo Used >"$HOME/pick"
stub omarchy 'exit 1'
remove
check "a menu that cannot be refreshed is reported" failed_saying "menu could not be refreshed"
check "the notification still says it was removed" contains "$HOME/notifications" "Cursor removed"
check "the notification names what was removed" contains "$HOME/notifications" "~/.local/share/icons/Used/cursors"
stub omarchy 'echo "omarchy $*" >>"$HOME/calls"'

wait_for_lock() {
  for _ in {1..100}; do
    if grep -qs lock "/proc/$1/wchan"; then return; fi
    sleep 0.05
  done
}
start
add_theme New
exec {held}>>"$HOME/.local/state/cursor-style/lock"
flock "$held"
cursor-style-remove Used >"$HOME/first" 2>&1 {held}>&- &
first=$!
wait_for_lock "$first"
printf "'New'\n" >"$HOME/gsettings-cursor-theme"
flock -u "$held"
wait "$first"
check "a cursor picked while waiting is kept" theme_is New

flock "$held"
cursor-style-remove "It's spare" >"$HOME/first" 2>&1 {held}>&- &
first=$!
cursor-style-remove "It's spare" >"$HOME/second" 2>&1 {held}>&- &
second=$!
wait_for_lock "$first"
wait_for_lock "$second"
flock -u "$held"
failed=0
wait "$first" || failed=$((failed + 1))
wait "$second" || failed=$((failed + 1))
check "of two removals of one cursor, one reports it is gone" test "$failed" = 1

add_theme Adwaita
cursor-style-set Adwaita >/dev/null
stub omarchy '[[ ! -e $HOME/pause ]] || { rm "$HOME/pause"; cursor-style-set New >/dev/null; }'
touch "$HOME/pause"
remove Adwaita
check "a cursor picked during the menu refresh is kept" theme_is New
stub omarchy 'echo "omarchy $*" >>"$HOME/calls"'

finish
