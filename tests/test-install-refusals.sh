set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

declare -A refusals=([none]="no cursor themes" [fake]="no cursor themes" [reserved]="cannot be used" [scaled-name]="cannot be used" [dash]="cannot be used" [newline]="cannot be used" [many]="too many files" [bomb]="too large" [skipped-bomb]="too large" [header-bomb]="too large")
for kind in "${!refusals[@]}"; do
  start_install_home
  archive "$kind" "$HOME/$kind.tar.gz"
  try_install "$HOME/$kind.tar.gz"
  check "$kind archive is refused" failed_saying "${refusals[$kind]}"
  check "$kind archive installs nothing" only_installed ""
  check "$kind archive leaves no temporary files" no_leftovers
done
start_install_home
printf 'plain text' >"$HOME/x.tar.gz"
try_install "$HOME/x.tar.gz"
check "a file that is not an archive is refused" failed_saying "not a tar or zip"

start_install_home
mkdir -p "$icons/Fresh Cursor/48x48/apps" "$icons/Fresh Cursor/cursors"
echo icon >"$icons/Fresh Cursor/48x48/apps/app.png"
echo old >"$icons/Fresh Cursor/cursors/left_ptr"
archive one "$HOME/one.tar.gz"
try_install "$HOME/one.tar.gz"
check "declining keeps the installed theme" contains "$icons/Fresh Cursor/cursors/left_ptr" old
check "declining applies nothing" nothing_applied
touch "$HOME/say-yes"
try_install "$HOME/one.tar.gz"
check "agreeing replaces the cursors" lacks "$icons/Fresh Cursor/cursors/left_ptr" old
check "replacing keeps the theme's icons" contains "$icons/Fresh Cursor/48x48/apps/app.png" icon
check "replacing leaves no temporary files" no_leftovers

start_install_home
archive escape-code "$HOME/one.tar.gz"
try_install "$HOME/one.tar.gz"
only_printable_names() { ! find "$icons" -print0 | grep -qzP '\x1b'; }
check "cursor files with control characters in their names are left out" only_printable_names
check "the other cursors are still installed" test -f "$icons/Fresh Cursor/cursors/left_ptr"

finish
