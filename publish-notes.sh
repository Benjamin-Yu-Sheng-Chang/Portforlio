#!/usr/bin/env bash
# Appends notes that are in notes/ but not yet in notes-index.json, dated today.
# Existing entries are never changed or removed. No git commands are run.
# Run from the repo root:  ./publish-notes.sh
set -euo pipefail
cd "$(dirname "$0")"

python3 - <<'PY'
import json, os, re, time

with open("notes-index.json") as f:
    data = json.load(f)
known = {e["name"] for e in data["notes"]}

today = time.strftime("%Y-%m-%d")
new = sorted(
    n for n in os.listdir("notes")
    if not n.startswith(".") and os.path.isfile(os.path.join("notes", n)) and n not in known
)
data["notes"] += [{"name": n, "date": today} for n in new]

def natural(name):
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", name)]

# latest date first, then title descending (natural order: tut11 before tut9)
data["notes"].sort(key=lambda e: natural(e["name"]), reverse=True)
data["notes"].sort(key=lambda e: e["date"], reverse=True)

with open("notes-index.json", "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")

print(f"added {len(new)}: {', '.join(new) or '-'}")
PY
