set -euo pipefail
source "$(dirname "$0")/common.sh"

new_home
odd_name="It's a \"Test\" \$HOME"
add_theme "Korkhon 2.0"
add_theme "$odd_name"
printf 'export MINE=kept\n' >"$HOME/.bash_profile"
"$ROOT/install.sh" >/dev/null
"$ROOT/install.sh" >/dev/null

one_profile_block() { [[ $(grep -c '>>> cursor-style >>>' "$HOME/.bash_profile") == 1 ]]; }
check "installing twice adds one profile block" one_profile_block
check "the rest of the profile is kept" contains "$HOME/.bash_profile" "export MINE=kept"
check "the original profile is backed up" test -f "$HOME/.bash_profile.cursor-style.bak"
backup_is_original() { [[ $(<"$HOME/.bash_profile.cursor-style.bak") == "export MINE=kept" ]]; }
check "a second install keeps the original backup" backup_is_original

launched_env() {
  XCURSOR_THEME=stale XCURSOR_SIZE=1 bash -lc 'exec "$@"' bash \
    bash -c 'printf "%s|%s" "$XCURSOR_THEME" "$XCURSOR_SIZE"'
}
launches_with() { [[ $(launched_env) == "$1" ]]; }

cursor-style-set --size 32 >/dev/null 2>&1 || true
rm -f "$HOME/calls"
cursor-style-set "Korkhon 2.0" >/dev/null
check "a launched app gets a theme with a space" launches_with "Korkhon 2.0|24"
cursor-style-set "$odd_name" >/dev/null
check "a launched app gets a theme with quotes and a dollar" launches_with "$odd_name|24"
check "switching does not restart the shell" lacks "$HOME/calls" "restart shell"

new_home
printf 'export MINE=kept\n' >"$HOME/.profile"
"$ROOT/install.sh" >/dev/null
check "an existing .profile is used when there is no .bash_profile" contains "$HOME/.profile" "cursor-style"
check "a .bash_profile is not created over an existing .profile" test ! -e "$HOME/.bash_profile"

finish
