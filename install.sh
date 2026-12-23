#!/bin/bash
# Install the cursor switcher and reload Appearance > Cursor from installed themes.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
BIN_DIR="${HOME}/.local/bin"

install -d "$BIN_DIR"
install -m 0755 "$ROOT/bin/cursor-style-set" "$BIN_DIR/cursor-style-set"
install -m 0755 "$ROOT/bin/cursor-style-menu" "$BIN_DIR/cursor-style-menu"
install -m 0755 "$ROOT/bin/cursor-style-scale" "$BIN_DIR/cursor-style-scale"
install -m 0755 "$ROOT/bin/cursor-menu" "$BIN_DIR/cursor-menu"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-current"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-size"
ln -sfn cursor-style-set "$BIN_DIR/cursor-style-speed"

for old in set menu current size speed; do
  rm -f "$BIN_DIR/omarchy-cursor-$old"
done

PROFILE="$HOME/.bash_profile"
for candidate in "$HOME/.bash_profile" "$HOME/.bash_login" "$HOME/.profile"; do
  if [[ -f $candidate ]]; then
    PROFILE=$candidate
    break
  fi
done
if ! grep -qsF '# >>> cursor-style >>>' "$PROFILE"; then
  if [[ -f $PROFILE ]]; then
    cp "$PROFILE" "$PROFILE.cursor-style.bak"
  fi
  cat >>"$PROFILE" <<'BLOCK'

# >>> cursor-style >>>
if [ -r "${XDG_STATE_HOME:-$HOME/.local/state}/cursor-style/env" ]; then
  . "${XDG_STATE_HOME:-$HOME/.local/state}/cursor-style/env"
fi
# <<< cursor-style <<<
BLOCK
fi

"$BIN_DIR/cursor-menu" reload

echo "Installed. Open Appearance → Cursor. After adding or removing a theme, run cursor-menu reload."
