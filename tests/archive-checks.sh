start_install_home
archive one "$HOME/my cursor.$type"
try_install "$HOME/my cursor.$type"
check "$type: a local archive installs" test -f "$icons/Fresh Cursor/cursors/left_ptr"
check "$type: aliases stay links" test -L "$icons/Fresh Cursor/cursors/arrow"
check "$type: the only theme is applied" contains "$HOME/calls" "setcursor Fresh Cursor 24"
check "$type: the new theme is in the menu" contains "$(menu_file)" "cursor-style-set 'Fresh Cursor'"
check "$type: temporary files are removed" no_leftovers

start_install_home
archive traversal "$HOME/evil.$type"
try_install "$HOME/evil.$type"
check "$type: a file aimed outside refuses the archive" failed_saying "outside"
check "$type: nothing is installed after a refusal" only_installed ""
check "$type: the cursor is left alone after a refusal" nothing_applied

for links in absolute-link climbing-link; do
  start_install_home
  archive "$links" "$HOME/linked.$type"
  try_install "$HOME/linked.$type"
  check "$type: $links is dropped" test ! -L "$icons/Linked/cursors/secret"
  check "$type: $links does not stop the install" test -f "$icons/Linked/cursors/left_ptr"
done

start_install_home
archive through-link "$HOME/evil.$type"
try_install "$HOME/evil.$type"
check "$type: files are not written through a link" test ! -e /tmp/left_ptr
