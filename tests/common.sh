ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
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
stub omarchy-notification-send 'printf "%s\n" "$*" >>"$HOME/notifications"'
stub omarchy-menu-select '
shift
while [[ $# -gt 0 && $1 != -- ]]; do printf "%s\n" "$1" >>"$HOME/picker"; shift; done
[[ -s $HOME/pick ]] || exit 1
cat "$HOME/pick"'
stub omarchy-menu-input '
[[ ! -e $HOME/typing ]] || { touch "$HOME/asked"; until [[ ! -e $HOME/typing ]]; do sleep 0.02; done; }
[[ -s $HOME/typed ]] || exit 1
cat "$HOME/typed"'
stub systemd-run 'echo "systemd-run $*" >>"$HOME/calls"'
stub xsetroot 'exit 0'
stub dbus-update-activation-environment 'exit 0'
stub gsettings '
store="$HOME/gsettings-$3"
if [[ $1 == set ]]; then
  value=${4//\\/\\\\} quote=$(printf "\\x27")
  if [[ $4 == *$quote* ]]; then quote="\""; value=${value//\"/\\\"}; fi
  printf "%s\n" "$quote$value$quote" >"$store"
else
  cat "$store" 2>/dev/null || { [[ $3 != cursor-theme ]] || printf "\\x27default\\x27\n"; }
fi'

new_home() {
  HOME=$(mktemp -d "$WORK/home.XXXXXX")
  export HOME
  export PATH="$HOME/.local/bin:$WORK/stubs:/usr/bin"
  unset XDG_CONFIG_HOME XDG_STATE_HOME XDG_DATA_HOME XDG_CACHE_HOME
}

add_theme() {
  python3 "$ROOT/tests/xcursor.py" make "$HOME/.local/share/icons/$1" 24,48
}

menu_file() { echo "$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"; }
contains() { grep -qF -- "$2" "$1"; }
lacks() { ! grep -qF -- "$2" "$1"; }

finish() {
  if ((failures)); then
    echo "$failures check(s) failed in $(basename "$0")"
    exit 1
  fi
}
