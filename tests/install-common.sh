stub gum '
printf "%s\n" "$*" >>"$HOME/gum-calls"
if [[ $1 == filter ]]; then cat >>"$HOME/gum-options"; fi
[[ $1 != confirm ]] || { [[ -e "$HOME/say-yes" ]]; exit; }
[[ -s "$HOME/answers" ]] || exit 130
head -n1 "$HOME/answers"
sed -i 1d "$HOME/answers"'
stub curl '
printf "%s\n" "$*" >>"$HOME/curl-calls"
while (($#)); do
  case $1 in --output) output=$2; shift ;; --url) url=$2; shift ;; esac
  shift
done
source="$HOME/web/$(basename "${url%%\?*}")"
[[ -f $source ]] || { echo "curl: (22) not found" >&2; exit 22; }
cp "$source" "$output"'

start_install_home() {
  new_home
  icons="$HOME/.local/share/icons"
  mkdir -p "$HOME/web" "$icons"
  "$ROOT/install.sh" >/dev/null
  rm -f "$HOME/calls"
  output=""
}
archive() { python3 "$ROOT/tests/archives.py" "$1" "$2"; }
install_from() { output=$(cursor-style-install "$@" 2>&1); status=$?; }
try_install() { install_from "$@" || true; }
succeeded() { ((status == 0)); }
failed_saying() { ((status != 0)) && [[ $output == *"$1"* ]]; }
nothing_applied() { [[ ! -e $HOME/calls ]] || lacks "$HOME/calls" "setcursor"; }
no_leftovers() { ! compgen -G "$icons/.cursor-style-staging/*" >/dev/null && ! compgen -G "$HOME/.cache/cursor-style-*" >/dev/null; }
only_installed() { [[ $(find "$icons" -mindepth 1 -maxdepth 1 -not -name 'cursor-style-scaled-*' -not -name default -printf '%f\n' | sort | paste -sd,) == "$1" ]]; }
