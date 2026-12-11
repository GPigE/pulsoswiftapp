import json
import re
import sys

devices = json.load(sys.stdin)["devices"]
candidates = []
for runtime, entries in devices.items():
    match = re.search(r"iOS-(\d+)-(\d+)", runtime)
    if not match:
        continue
    version = (int(match.group(1)), int(match.group(2)))
    for entry in entries:
        name = entry.get("name", "")
        if not entry.get("isAvailable", True) or not name.startswith("iPhone"):
            continue
        plain = re.fullmatch(r"iPhone \d+", name) is not None
        candidates.append((version, plain, name, entry["udid"]))

if not candidates:
    sys.exit("No hay simuladores de iPhone disponibles")

candidates.sort(key=lambda c: (c[0], c[1]))
print(candidates[-1][3])
