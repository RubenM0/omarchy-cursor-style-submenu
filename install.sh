#!/bin/bash
# Install the cursor switcher and reload Appearance > Cursor from installed themes.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
BIN_DIR="${HOME}/.local/bin"

install -d "$BIN_DIR"
install -m 0755 "$ROOT/bin/cursor-style-set" "$BIN_DIR/cursor-style-set"
install -m 0755 "$ROOT/bin/cursor-style-menu" "$BIN_DIR/cursor-style-menu"
install -m 0755 "$ROOT/bin/cursor-menu" "$BIN_DIR/cursor-menu"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-current"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-size"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-speed"

for old in set menu current size speed; do
  rm -f "$BIN_DIR/omarchy-cursor-$old"
done

"$BIN_DIR/cursor-menu" reload

echo "Installed. Open Appearance → Cursor. After adding or removing a theme, run cursor-menu reload."
