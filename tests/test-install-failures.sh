set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

in_menu() { contains "$(menu_file)" "cursor-style-set '$1'"; }

for kind in header-only bad-hotspot bad-name; do
  start_install_home
  add_theme Seed
  cp -r "$icons/Seed" "$HOME/original"
  archive "$kind" "$HOME/seed.tar"
  touch "$HOME/say-yes"
  try_install "$HOME/seed.tar"
  check "$kind: a theme with no usable cursors is refused" failed_saying "no cursor themes"
  check "$kind: the working theme is kept" diff -r "$HOME/original" "$icons/Seed"
done

start_install_home
archive partly-damaged "$HOME/partly.tar"
try_install "$HOME/partly.tar"
check "a damaged cursor is left out of a good theme" test -f "$icons/Partly/cursors/left_ptr" -a ! -e "$icons/Partly/cursors/watch"

for kind in plain mid-header compressed; do
  start_install_home
  archive cut-short "$HOME/cut.tar"
  end=$(python3 "$ROOT/tests/archives.py" first-member-end "$HOME/cut.tar")
  if [[ $kind == plain ]]; then
    truncate -s "$end" "$HOME/cut.tar"
  elif [[ $kind == mid-header ]]; then
    truncate -s "$((end + 100))" "$HOME/cut.tar"
  else
    gzip "$HOME/cut.tar"
    mv "$HOME/cut.tar.gz" "$HOME/cut.tar"
    truncate -s -4 "$HOME/cut.tar"
  fi
  try_install "$HOME/cut.tar"
  check "a $kind archive that is cut short is refused" failed_saying "tar or zip"
  check "a $kind archive that is cut short installs nothing" only_installed ""
done

start_install_home
ln -s "$HOME" "$icons/Light"
archive two "$HOME/two.tar.gz"
try_install "$HOME/two.tar.gz"
check "a failure part way through a pack is reported" failed_saying "is a link"
check "themes installed before a failure reach the menu" in_menu Dark

start_install_home
archive one "$HOME/one.tar.gz"
stub hyprctl '[[ $1 != setcursor ]]'
try_install "$HOME/one.tar.gz"
check "a failed switch is reported" failed_saying "switching"
check "a theme that could not be switched to reaches the menu" in_menu "Fresh Cursor"
stub hyprctl 'echo "hyprctl $*" >>"$HOME/calls"'

start_install_home
archive one "$HOME/one.tar.gz"
mkdir -p "$HOME/.local/state/cursor-style"
exec {held}>>"$HOME/.local/state/cursor-style/lock"
flock "$held"
cursor-style-install "$HOME/one.tar.gz" >"$HOME/first" 2>&1 {held}>&- &
first=$!
cursor-style-install "$HOME/one.tar.gz" >"$HOME/second" 2>&1 {held}>&- &
second=$!
for job in "$first" "$second"; do
  for _ in {1..100}; do
    if grep -q lock "/proc/$job/wchan"; then break; fi
    sleep 0.05
  done
done
flock -u "$held"
exec {held}>&-
failed=0
wait "$first" || failed=$((failed + 1))
wait "$second" || failed=$((failed + 1))
check "of two installs of one theme, one stops" test "$failed" = 1
check "the one that stops says why" grep -q "appeared in ~/.local/share/icons/Fresh Cursor while" "$HOME/first" "$HOME/second"

start_install_home
archive two "$HOME/two.tar.gz"
echo '{ ' >"$(menu_file)"
try_install "$HOME/two.tar.gz"
check "a menu that cannot be refreshed is reported" failed_saying "menu could not be refreshed"

start_install_home
archive one "$HOME/one.tar.gz"
stub gum 'kill -HUP "$PPID"; sleep 1'
add_theme "Fresh Cursor"
try_install "$HOME/one.tar.gz"
check "closing the terminal removes the temporary files" no_leftovers

finish
