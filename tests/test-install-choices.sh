set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

start_install_home
archive one "$HOME/dropped it's.tar.gz"
echo "'$HOME/dropped it'\\''s.tar.gz' " >"$HOME/answers"
try_install
check "a dropped, quoted path works" succeeded
start_install_home
archive one "$HOME/a b.tar.gz"
try_install "file://$HOME/a%20b.tar.gz"
check "a file:// link works" succeeded
start_install_home
try_install
cancelled() { ((status == 130)); }
check "cancelling the prompt exits quietly" cancelled

start_install_home
archive two "$HOME/two.tar.gz"
echo Dark >"$HOME/answers"
try_install "$HOME/two.tar.gz"
check "every theme in a pack is installed" only_installed "Dark,Light"
check "the chosen theme is applied" contains "$HOME/calls" "setcursor Dark 24"
start_install_home
archive two "$HOME/two.tar.gz"
try_install "$HOME/two.tar.gz"
check "skipping the choice still succeeds" succeeded
check "skipping the choice keeps the current cursor" nothing_applied
check "skipping the choice still updates the menu" contains "$(menu_file)" "cursor-style-set 'Light'"

start_install_home
archive bare "$HOME/Bare Theme.tar.gz"
try_install "$HOME/Bare Theme.tar.gz"
check "a pack without a theme folder is named after the file" only_installed "Bare Theme"

start_install_home
archive extra "$HOME/extra.tar.gz"
try_install "$HOME/extra.tar.gz"
check "only cursor files are copied" test ! -e "$icons/Fresh Cursor/run.sh" -a ! -e "$icons/Fresh Cursor/cursors/nested"
check "nothing from the archive runs" test ! -e "$HOME/ran"

start_install_home
archive two "$HOME/two.tar.gz"
try_install "$HOME/two.tar.gz"
names_folders() { [[ $output == *"Installed Dark in ~/.local/share/icons/Dark"* && $output == *"Installed Light in ~/.local/share/icons/Light"* ]]; }
check "every installed theme is listed with its folder" names_folders
try_install "$HOME/two.tar.gz"
names_kept_folder() { [[ $output == *"Kept the Dark you already have in ~/.local/share/icons/Dark"* ]]; }
check "a kept theme is listed with its folder" names_kept_folder

start_install_home
add_theme "Fresh Cursor"
mkdir -p "$HOME/.icons"
mv "$icons/Fresh Cursor" "$HOME/.icons/"
archive one "$HOME/one.tar.gz"
try_install "$HOME/one.tar.gz"
names_both_folders() { contains "$HOME/gum-calls" "~/.icons/Fresh Cursor" && contains "$HOME/gum-calls" "~/.local/share/icons/Fresh Cursor"; }
check "installing over a cursor kept elsewhere names both folders" names_both_folders

finish
