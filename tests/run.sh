#!/bin/bash

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
failures=0

check() {
  local description=$1
  shift
  if "$@"; then
    echo "ok   $description"
  else
    echo "FAIL $description"
    failures=$((failures + 1))
  fi
}

stub() {
  printf '#!/bin/bash\n%s\n' "$2" >"$WORK/stubs/$1"
  chmod +x "$WORK/stubs/$1"
}

mkdir -p "$WORK/stubs"
stub omarchy 'echo "omarchy $*" >>"$HOME/calls"'
stub hyprctl 'echo "hyprctl $*" >>"$HOME/calls"'
stub systemctl 'exit 0'
stub systemd-run 'echo "systemd-run $*" >>"$HOME/calls"'
stub xsetroot 'exit 0'
stub dbus-update-activation-environment 'exit 0'
stub gsettings '
store="$HOME/gsettings-$3"
if [[ $1 == set ]]; then printf "%s\n" "$4" >"$store"; else cat "$store" 2>/dev/null; fi'

new_home() {
  HOME=$(mktemp -d "$WORK/home.XXXXXX")
  export HOME
  export PATH="$HOME/.local/bin:$WORK/stubs:/usr/bin"
  unset XDG_CONFIG_HOME XDG_STATE_HOME XDG_DATA_HOME
}

add_theme() {
  mkdir -p "$HOME/.local/share/icons/$1/cursors"
  printf 'cursor' >"$HOME/.local/share/icons/$1/cursors/left_ptr"
}

menu_file() { echo "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"; }
contains() { grep -qF -- "$2" "$1"; }
lacks() { ! grep -qF -- "$2" "$1"; }

source "$ROOT/tests/install-script.sh"
source "$ROOT/tests/switching.sh"

echo
if ((failures)); then
  echo "$failures check(s) failed"
  exit 1
fi
echo "All checks passed"
