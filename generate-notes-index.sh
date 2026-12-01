#!/usr/bin/env bash
# Regenerates notes-index.json from the notes/ folder.
# Run from the repo root:  ./generate-notes-index.sh
set -euo pipefail
cd "$(dirname "$0")"

python3 - <<'EOF'
import json, os, re, time

entries = []
for name in sorted(os.listdir("notes")):
    path = os.path.join("notes", name)
    if name.startswith(".") or not os.path.isfile(path):
        continue
    entries.append({
        "name": name,
        "date": time.strftime("%Y-%m-%d", time.localtime(os.path.getmtime(path))),
    })

def natural(name):
    return [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", name)]

# latest date first, then title descending (natural order: tut11 before tut9)
entries.sort(key=lambda e: natural(e["name"]), reverse=True)
entries.sort(key=lambda e: e["date"], reverse=True)

with open("notes-index.json", "w") as f:
    json.dump({"notes": entries}, f, indent=2)
    f.write("\n")

print(f"wrote notes-index.json ({len(entries)} entries)")
EOF
