set -euo pipefail
source "$(dirname "$0")/common.sh"

new_home
add_theme Base
add_theme $'line\u2028break'
"$ROOT/install.sh" >/dev/null
menu=$(menu_file)

as_omarchy_reads_it() {
  python3 -I - "$menu" <<'PY'
import json, re, sys
text = open(sys.argv[1], encoding="utf-8").read()
text = re.sub(r"^\s*//[^\n]*(\n|$)", "", text, flags=re.M)
print(json.dumps(json.loads(re.sub(r",(\s*[}\]])", r"\1", text))))
PY
}
reads() { as_omarchy_reads_it | jq -e "$1" >/dev/null; }
reload_from() {
  printf "$1" >"$menu"
  cursor-menu reload
}

reload_from '{\n "style.cursor.old": {}, "personal": {"label":"a } , b"}\n}\n'
check "a row sharing a line with an old cursor row is kept" reads '.personal.label == "a } , b" and .["style.cursor.old"] == null'
reload_from '{\n  "appearance.cursor": {\n    "label": "Old"\n  },\n  "personal": {\n    "label": "Kept"\n  }\n}\n'
check "rows written over several lines are replaced whole" reads '.personal.label == "Kept" and .["appearance.cursor"].label == "Cursor Style"'
reload_from '{"style.cursor.old":{"action":"omarchy-cursor-set Base"}}'
check "a menu on one line is migrated" reads '.["style.cursor.old"] == null and .["appearance.cursor"].label == "Cursor Style"'
reload_from '{\n  "mine": {"label":"Mine"}\n  // a note, with "quotes" and a }\n}\n'
check "a comment at the end does not break the menu" reads '.mine.label == "Mine" and .["appearance.cursor"].label == "Cursor Style"'
check "comments are kept" contains "$menu" "// a note"
reload_from '{\n  "items": {\n    "mine": {"label":"Mine"}\n  }\n}\n'
check "rows go inside an items wrapper" reads '.items.mine.label == "Mine" and .items["appearance.cursor"].label == "Cursor Style"'
reload_from '// only a comment\n'
check "a menu with only comments gets the rows" reads '.["appearance.cursor"].label == "Cursor Style"'

before=$(<"$menu")
cursor-menu reload
unchanged() { [[ $(<"$menu") == "$before" ]]; }
check "reloading again changes nothing" unchanged
check "a theme name with a line break is left out" lacks "$menu" "break"

reload_broken() { ! cursor-menu reload 2>/dev/null; }
printf '{ "mine": {' >"$menu"
check "an unfinished menu is reported" reload_broken
before='{ "mine": {'
check "an unfinished menu is left alone" unchanged

before='{"appearance.cursor":{} "mine":{}}'
echo "$before" >"$menu"
check "a menu with a missing comma is reported" reload_broken
check "a menu with a missing comma is left alone" unchanged

echo '{}' >"$HOME/dotfile"
ln -sf "$HOME/dotfile" "$menu"
cursor-menu reload
check "a linked menu stays a link" test -L "$menu"
check "a linked menu is updated" contains "$HOME/dotfile" "appearance.cursor"

finish
