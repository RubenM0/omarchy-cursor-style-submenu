set -euo pipefail
source "$(dirname "$0")/common.sh"
source "$(dirname "$0")/install-common.sh"

listing() {
  python3 - "$HOME/web/1234" "$@" <<'PY'
import json, sys
output, kind, *files = sys.argv[1:]
item = {"id": 1234, "name": "Test pack", "typename": kind}
for number, entry in enumerate(files, 1):
    name, md5 = entry.split("|")
    item[f"downloadname{number}"] = name
    item[f"downloadlink{number}"] = f"https://files.example/{name}"
    item[f"downloadmd5sum{number}"] = md5
json.dump({"status": "ok", "data": [item]}, open(output, "w"))
PY
}
start_install_home
archive one "$HOME/web/linux.tar.gz"
sum=$(md5sum <"$HOME/web/linux.tar.gz" | cut -d' ' -f1)
listing Cursors "linux.tar.gz|$sum" "pack-Windows.zip|" "github-page|"
for page in "https://www.gnome-look.org/p/1234" "https://www.gnome-look.org/p/1234/" "pling.com/p/1234?x=1" "https://www.opendesktop.org/s/Gnome/p/1234" "https://store.kde.org/p/1234"; do
  rm -rf "$icons/Fresh Cursor"
  try_install "$page"
  check "page link works: $page" succeeded
done
check "a single usable download needs no question" test ! -e "$HOME/gum-options"
check "downloads are limited to https" contains "$HOME/curl-calls" "--proto-redir =https"

start_install_home
archive one "$HOME/web/linux.tar.gz"
listing Cursors "linux.tar.gz|00000000000000000000000000000000"
try_install https://www.gnome-look.org/p/1234
check "a wrong checksum is refused" failed_saying "checksum"
listing Cursors "linux.tar.gz|"
try_install https://www.gnome-look.org/p/1234
says_unchecked() { succeeded && [[ $output == *"no checksum"* ]]; }
check "a missing checksum is mentioned" says_unchecked

start_install_home
archive one "$HOME/web/b.tar.gz"
listing Cursors "a.tar.gz|" "b.tar.gz|" "macOS.tar.xz|" "x_macos.zip|"
echo b.tar.gz >"$HOME/answers"
try_install https://www.gnome-look.org/p/1234
check "the chosen download is used" succeeded
options_are() { [[ $(paste -sd, "$HOME/gum-options") == "$1" ]]; }
check "only Linux archives are offered" options_are "a.tar.gz,b.tar.gz,macOS.tar.xz"

start_install_home
archive one "$HOME/web/x.zip"
listing Cursors "x.zip|" "x.zip|"
echo "x.zip (2)" >"$HOME/answers"
try_install https://www.gnome-look.org/p/1234
check "downloads with the same name can be told apart" options_are "x.zip,x.zip (2)"
check "the second download with the same name can be chosen" succeeded
for field in '"downloadname01":"a.zip"' '"downloadname1٢":"a.zip","downloadlink1٢":"https://host/a"' '"downloadname1":"a.zip","downloadlink1":"https://[bad"'; do
  echo "{\"data\":[{\"name\":\"T\",\"typename\":\"Cursors\",$field}]}" >"$HOME/web/1234"
  try_install https://www.gnome-look.org/p/1234
  explains_itself() { ((status == 1)) && [[ $output != *Traceback* ]]; }
  check "a broken listing is explained: $field" explains_itself
done

start_install_home
listing "Icon Themes" "a.tar.gz|"
try_install https://www.gnome-look.org/p/1234
check "a page that is not a cursor is refused" failed_saying "not a cursor"
try_install https://www.gnome-look.org/p/9999
check "a failed download says so" failed_saying "download"
try_install http://example.com/a.tar.gz
check "plain http is refused" failed_saying "https"
try_install "$HOME/missing.tar.gz"
check "a missing file is reported" failed_saying "find"
archive one "$HOME/web/direct.tar.gz"
try_install "https://example.com/direct.tar.gz?download=1"
check "a direct link works" succeeded

menu_rows() { [[ $(grep -c "$1" "$(menu_file)") == 1 ]]; }
cursor-menu reload
check "Install is in the Cursor Style menu once" menu_rows '"appearance.cursor.install":'
check "Cursor Style is in the Install menu once" menu_rows '"install.style.cursor":.*"label":"Cursor Style"'

finish
