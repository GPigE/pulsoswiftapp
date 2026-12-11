import json
import os
import re
import sys

folder = sys.argv[1]
manifest_path = os.path.join(folder, "manifest.json")
if not os.path.exists(manifest_path):
    sys.exit(0)

with open(manifest_path) as handle:
    manifest = json.load(handle)


def walk(node):
    if isinstance(node, dict):
        if "exportedFileName" in node:
            yield node
        for value in node.values():
            yield from walk(value)
    elif isinstance(node, list):
        for value in node:
            yield from walk(value)


for item in walk(manifest):
    source = os.path.join(folder, item["exportedFileName"])
    suggested = item.get("suggestedHumanReadableName") or item["exportedFileName"]
    base = re.sub(r"_\d+_[0-9A-Fa-f-]{36}", "", os.path.splitext(suggested)[0])
    target = os.path.join(folder, base + os.path.splitext(item["exportedFileName"])[1])
    if os.path.exists(source) and not os.path.exists(target):
        os.rename(source, target)
