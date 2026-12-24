#!/bin/bash
# Install the cursor switcher and reload Appearance > Cursor Style from installed themes.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
BIN_DIR="${HOME}/.local/bin"

install -d "$BIN_DIR"
for command in cursor-menu cursor-style-{install,menu,remove,save,scale,set}; do
  install -m 0755 "$ROOT/bin/$command" "$BIN_DIR/$command"
done
install -m 0644 "$ROOT/bin/cursor_style_common.py" "$BIN_DIR/cursor_style_common.py"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-current"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-size"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-speed"

for old in set menu; do
  if grep -qsxE '# Apply an Xcursor theme (or size )?and keep it across login\.|"""Build the Style > Cursor menu from cursor themes installed on this machine\.' "$BIN_DIR/omarchy-cursor-$old"; then
    rm "$BIN_DIR/omarchy-cursor-$old"
  fi
done
for old in current size speed; do
  if [[ $(readlink "$BIN_DIR/omarchy-cursor-$old") == omarchy-cursor-set ]]; then
    rm "$BIN_DIR/omarchy-cursor-$old"
  fi
done

PROFILE="$HOME/.bash_profile"
for candidate in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do
  if [[ -f $candidate ]]; then
    PROFILE=$candidate
    break
  fi
done
"$BIN_DIR/cursor-style-save" profile "$PROFILE"

"$BIN_DIR/cursor-menu" reload

echo "Installed. Open Appearance → Cursor Style. After adding or removing a theme, run cursor-menu reload."
