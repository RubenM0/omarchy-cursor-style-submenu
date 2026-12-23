set -euo pipefail
source "$(dirname "$0")/common.sh"

new_home
icons="$HOME/.local/share/icons"
python3 "$ROOT/tests/xcursor.py" make "$icons/Pixel 3" 32
python3 "$ROOT/tests/xcursor.py" make "$icons/Full" 32,64,128
"$ROOT/install.sh" >/dev/null

scaled="$icons/cursor-style-scaled-Pixel 3"
images_are() { [[ $(python3 "$ROOT/tests/xcursor.py" describe "$1" | tr '\n' ' ') == "$2 " ]]; }

cursor-style-set "Pixel 3" >/dev/null
cursor-style-set --size 64 >/dev/null
check "a 32 px theme gets exact 64 and 128 px images" \
  images_are "$scaled-64/cursors/left_ptr" "64:64x64@16,8/40 64:64x64@16,8/41 128:128x128@32,16/40 128:128x128@32,16/41"
check "cursor aliases still work" images_are "$scaled-64/cursors/arrow" \
  "64:64x64@16,8/40 64:64x64@16,8/41 128:128x128@32,16/40 128:128x128@32,16/41"
check "Hyprland is given the scaled copy" contains "$HOME/calls" "hyprctl setcursor cursor-style-scaled-Pixel 3-64 64"
current_is() { [[ $(cursor-style-current) == "$1" ]]; }
check "the current theme is still the original" current_is "Pixel 3"
check "scaled copies stay out of the menu" lacks "$(menu_file)" "cursor-style-scaled"

cursor-style-set --size 40 >/dev/null
check "an in-between size is exact" \
  images_are "$scaled-40/cursors/left_ptr" "40:40x40@10,5/40 40:40x40@10,5/41 80:80x80@20,10/40 80:80x80@20,10/41"
check "the previous scaled copy is removed" test ! -e "$scaled-64"

cursor-style-set --size 64 >/dev/null
cursor-style-set Full >/dev/null
no_scaled_copies() { ! compgen -G "$icons/cursor-style-scaled-*" >/dev/null; }
check "a theme that ships the size is used directly" no_scaled_copies
check "the original theme is untouched" images_are "$icons/Pixel 3/cursors/left_ptr" "32:32x32@8,4/40 32:32x32@8,4/41"

printf 'not a cursor' >"$icons/Pixel 3/cursors/thumbnail.png"
cursor-style-set "Pixel 3" >/dev/null 2>&1
check "a stray file among the cursors does not stop scaling" test -f "$scaled-64/cursors/left_ptr"
check "a stray file is left out of the scaled copy" test ! -e "$scaled-64/cursors/thumbnail.png"

add_theme Broken
printf 'Xcur\x10' >"$icons/Broken/cursors/left_ptr"
broken_output=$(cursor-style-set Broken 2>&1)
check "an unreadable theme is applied unscaled" contains "$HOME/calls" "hyprctl setcursor Broken 64"
says_why() { [[ $broken_output == *"Could not scale Broken"* ]]; }
check "a scaling failure is reported" says_why

refuses() {
  local output
  if output=$(ulimit -v 2000000; timeout 20 cursor-style-scale "$1" 64 2>&1); then
    return 1
  fi
  [[ $output == *"Could not scale $1: "*"too large"* ]]
}
python3 "$ROOT/tests/xcursor.py" make "$icons/Mislabelled" 64
python3 "$ROOT/tests/xcursor.py" mislabel "$icons/Mislabelled/cursors/left_ptr" 1
check "a picture that would grow too large is refused" refuses Mislabelled
python3 "$ROOT/tests/xcursor.py" make "$icons/Repeated" 128
python3 "$ROOT/tests/xcursor.py" repeat "$icons/Repeated/cursors/left_ptr" 20000
check "a small file that unpacks to too much data is refused" refuses Repeated
python3 "$ROOT/tests/xcursor.py" make "$icons/Countless" 1
python3 "$ROOT/tests/xcursor.py" repeat "$icons/Countless/cursors/left_ptr" 12000000
check "a file listing millions of tiny pictures is refused" refuses Countless

cursor-style-scale "Pixel 3" 48 >/dev/null
cursor-style-scale "Pixel 3" 48 --factors 3 >/dev/null
has_size() { [[ $(cursor-style-menu --sizes "$1") == *"$2"* ]]; }
check "a sharper monitor gets its larger pictures" has_size "cursor-style-scaled-Pixel 3-48" 144
before=$(md5sum <"$scaled-48/cursors/left_ptr")
rm -r "$icons/Pixel 3"
python3 "$ROOT/tests/xcursor.py" make "$icons/Pixel 3" 48
cursor-style-scale "Pixel 3" 48 --factors 3 >/dev/null
refreshed() { [[ $(md5sum <"$scaled-48/cursors/left_ptr") != "$before" ]]; }
check "replacing a theme refreshes its scaled copy" refreshed

mkdir "$HOME/elsewhere"
ln -s "$HOME/elsewhere" "$icons/cursor-style-scaled-Pixel 3-56"
not_reused() { ! cursor-style-scale "Pixel 3" 56 2>/dev/null; }
check "a link in place of the scaled copy is refused" not_reused

add_theme Damaged
printf 'BAD!' | dd of="$icons/Damaged/cursors/left_ptr" bs=1 seek=68 conv=notrunc status=none
refuses_damaged() { [[ $(cursor-style-scale Damaged 96 2>&1) == *"is damaged"* ]]; }
check "a damaged picture is refused" refuses_damaged

add_theme Padded
truncate -s 1G "$icons/Padded/cursors/left_ptr"
reads_little() { (ulimit -v 200000; cursor-style-scale Padded 48 >/dev/null 2>&1); }
check "a padded file is not read into memory" reads_little

mkdir -p "$icons/.cursor-style-staging/abandoned" "$icons/.cursor-style-mine"
cursor-style-set "Pixel 3" >/dev/null
check "work left by an interrupted run is removed" test ! -e "$icons/.cursor-style-staging/abandoned"
check "a hidden folder with a similar name is kept" test -d "$icons/.cursor-style-mine"

add_theme Escape
printf 'Xcur\x10' >"$icons/Escape/cursors/"$'\e]0;x\a'
no_escape_codes() { ! cursor-style-scale Escape 96 2>&1 | grep -qP '\x1b'; }
check "file names cannot send control codes to the terminal" no_escape_codes

finish
