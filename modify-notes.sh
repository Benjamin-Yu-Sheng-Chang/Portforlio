#!/usr/bin/env bash
# Syncs notes-index.json with the notes/ folder without touching existing dates.
# Files already in the index keep their first-upload date; new files get today's
# date; files that were deleted are dropped. Does not commit or push.
# Run from the repo root:  ./modify-notes.sh
set -euo pipefail
cd "$(dirname "$0")"

python3 - <<'PY'
import json, os, re, time

old = {}
if os.path.exists("notes-index.json"):
    with open("notes-index.json") as f:
        old = {e["name"]: e["date"] for e in json.load(f)["notes"]}

today = time.strftime("%Y-%m-%d")
entries = []
for name in os.listdir("notes"):
    if name.startswith(".") or not os.path.isfile(os.path.join("notes", name)):
        continue
    entries.append({"name": name, "date": old.get(name, today)})

def natural(name):
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", name)]

# latest date first, then title descending (natural order: tut11 before tut9)
entries.sort(key=lambda e: natural(e["name"]), reverse=True)
entries.sort(key=lambda e: e["date"], reverse=True)

with open("notes-index.json", "w") as f:
    json.dump({"notes": entries}, f, indent=2)
    f.write("\n")

added = [e["name"] for e in entries if e["name"] not in old]
removed = [n for n in old if n not in {e["name"] for e in entries}]
print(f"wrote notes-index.json ({len(entries)} entries, +{len(added)} -{len(removed)})")
PY
