set -euo pipefail
source "$(dirname "$0")/common.sh"

themes() {
  new_home
  local name
  for name in "$@"; do mkdir -p "$HOME/.local/share/icons/$name/cursors"; done
  listed=$("$ROOT/bin/cursor-style-menu" | python3 "$ROOT/tests/menu_paths.py")
}
shows() { grep -qxF -- "$1" <<<"$listed"; }
each_once() {
  local folder
  for folder in "$HOME/.local/share/icons/"*; do
    [[ $(grep -cE -- " = $(printf '%s' "${folder##*/}" | sed 's/[][\.*^$+?(){}|]/\\&/g')\$" <<<"$listed") == 1 ]] || return 1
  done
}

themes Bibata-Ice Bibata-Amber
check "two related themes stay on the main list" shows "Bibata-Ice = Bibata-Ice"

themes Bibata-Modern-Ice Bibata-Modern-Classic Bibata-Original-Amber tetoW
check "three related themes share a submenu" shows "Bibata > Modern Ice = Bibata-Modern-Ice"
check "a single theme stays on the main list" shows "Teto = tetoW"

themes Nordzy-cursors Nordzy-cursors-white nordzy_cursors_left
check "a theme named like its pack is called Standard" shows "Nordzy > Standard = Nordzy-cursors"
check "upper and lower case belong together" shows "Nordzy > Left = nordzy_cursors_left"

themes Straße-red STRASSE-blue Straße-green
check "letters with two spellings belong together" shows "STRASSE > Blue = STRASSE-blue"

twelve=(Pack-{red,blue}-{1..6})
themes "${twelve[@]}"
check "a pack of twelve is one list" shows "Pack > Red 1 = Pack-red-1"
themes "${twelve[@]}" Pack-green
check "a pack of thirteen is split" shows "Pack > Red > 1 = Pack-red-1"
check "a theme without a group stays in its pack" shows "Pack > Green = Pack-green"
check "every theme of a split pack is listed once" each_once
themes Pack-{red,blue}-{1..7}
check "a submenu with only two rows is skipped" shows "Pack Red > 1 = Pack-red-1"

retrosmart=(retrosmart-xcursor-{win,mac}-ish-{classic,violet,rose-pine,gruvbox,inverted}{,-shadow} retrosmart-xcursor-win-3d-{blue,red,green}{,-shadow,-hourglass,-hourglass-shadow,-hand_stopwatch,-hand_stopwatch-shadow})
themes "${retrosmart[@]}"
check "a large pack is split into families" shows "Retrosmart > Mac Ish > Rose Pine Shadow = retrosmart-xcursor-mac-ish-rose-pine-shadow"
check "a large family is split again" shows "Retrosmart > Win 3D > Blue > Standard = retrosmart-xcursor-win-3d-blue"
check "every theme of a large pack is listed once" each_once

themes size remove install custom size-a size-b "It's a" "It's b" "It's c" ___ __ "日本 one" "日本 two" "日本 three" a-b a_b "a b" cursors cursor-x cursor-y
check "odd names are listed once" each_once
check "a pack with a quote in its name is grouped" shows "It's > A = It's a"

HOME_MENU=$(menu_file)
"$ROOT/bin/cursor-style-menu" --reload
cp "$HOME_MENU" "$HOME/before"
"$ROOT/bin/cursor-style-menu" --reload
check "reloading a grouped menu changes nothing" cmp "$HOME/before" "$HOME_MENU"

finish
