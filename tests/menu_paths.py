"""Print each theme row of a menu fragment as "Label > Label = theme folder"."""

import json
import sys

rows = json.loads("{" + sys.stdin.read().rstrip().rstrip(",") + "}", object_pairs_hook=list)
menu = {}
for key, fields in rows:
    if key in menu:
        sys.exit(f"two rows are called {key}")
    menu[key] = dict(fields)
for key, fields in menu.items():
    if not fields.get("action", "").startswith("cursor-style-set '"):
        continue
    parts = key.split(".")
    parents = [".".join(parts[:end]) for end in range(3, len(parts) + 1)]
    print(" > ".join(menu[parent]["label"] for parent in parents), "=", fields["description"])
