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

rm -f "$HOME/calls"
cursor-style-set "Korkhon 2.0" >/dev/null
check "a launched app gets a theme with a space" launches_with "Korkhon 2.0|24"
cursor-style-set "$odd_name" >/dev/null
check "a launched app gets a theme with quotes and a dollar" launches_with "$odd_name|24"
size_after_typing() {
  local LC_ALL=en_US.utf8
  export LC_ALL
  cursor-style-set --size 24 >/dev/null
  rm -f "$HOME/notifications"
  printf '%s' "$1" >"$HOME/typed"
  cursor-style-set --size custom >/dev/null 2>&1 || true
  cursor-style-size
}
for size in 8 36 128 " 36 "; do
  check "a typed size of '$size' is used" test "$(size_after_typing "$size")" = "${size// /}"
done
for size in 7 129 0 -36 "3 6" 036 36.5 36px big 99999999999999999999 $'36\n999' ٢٠٠; do
  name=${size//$'\n'/ and }
  check "a typed size of '$name' changes nothing" test "$(size_after_typing "$size")" = 24
  check "a typed size of '$name' is explained" contains "$HOME/notifications" "8 to 128"
done
check "leaving the size box changes nothing" test "$(size_after_typing "")" = 24
check "leaving the size box says nothing" test ! -e "$HOME/notifications"
refuses_other_digits() { ! LC_ALL=en_US.utf8 cursor-style-set --size ٢٠٠ 2>/dev/null && [[ $(cursor-style-size) == 24 ]]; }
check "digits from another alphabet are refused in a terminal" refuses_other_digits
cp "$WORK/stubs/omarchy-menu-input" "$WORK/size-box"
stub omarchy-menu-input 'exit 127'
cursor-style-set --size custom >/dev/null 2>&1 || true
check "a size box that cannot open is explained" contains "$HOME/notifications" "could not be opened"
cp "$WORK/size-box" "$WORK/stubs/omarchy-menu-input"
contains_custom_row() { cursor-style-menu | grep -q '"appearance.cursor.size.custom".*--size custom'; }
check "Custom is in the Size menu" contains_custom_row
custom_is_checked() {
  local test
  test=$(cursor-style-menu | python3 -c 'import json, sys; print(json.loads("{" + sys.stdin.read().rstrip().rstrip(",") + "}")["appearance.cursor.size.custom"]["checked"])')
  bash -c "$test"
}
custom_is_unchecked() { ! custom_is_checked; }
check "Custom is not ticked for a listed size" custom_is_unchecked
size_after_typing 36 >/dev/null
check "Custom is ticked for any other size" custom_is_checked

touch "$HOME/typing"
cursor-style-set --size custom >/dev/null 2>&1 &
typing=$!
for _ in {1..100}; do [[ ! -e $HOME/asked ]] || break; sleep 0.02; done
switches_while_typing() { [[ -e $HOME/asked ]] && timeout 10 cursor-style-set "Korkhon 2.0" >/dev/null; }
check "another switch works while the size box is open" switches_while_typing
rm "$HOME/typing"
wait "$typing" || true
current=$(cursor-style-current)
check "a typed size keeps the cursor picked meanwhile" test "$current|$(cursor-style-size)" = "Korkhon 2.0|36"

check "switching does not restart the shell" lacks "$HOME/calls" "restart shell"

new_home
printf 'export MINE=kept\n' >"$HOME/.profile"
"$ROOT/install.sh" >/dev/null
check "an existing .profile is used when there is no .bash_profile" contains "$HOME/.profile" "cursor-style"
check "a .bash_profile is not created over an existing .profile" test ! -e "$HOME/.bash_profile"

finish
