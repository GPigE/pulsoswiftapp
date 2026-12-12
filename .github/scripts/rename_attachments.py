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
    if not os.path.exists(source):
        continue
    extension = os.path.splitext(item["exportedFileName"])[1].lower()
    if extension not in (".png", ".jpg", ".jpeg", ".heic"):
        os.remove(source)
        continue
    suggested = item.get("suggestedHumanReadableName") or item["exportedFileName"]
    base = re.sub(r"_\d+_[0-9A-Fa-f-]{36}", "", os.path.splitext(suggested)[0])
    base = re.sub(r'[\\/:*?"<>|\r\n]+', "_", base).strip(" ._") or "captura"
    target = os.path.join(folder, base + extension)
    if not os.path.exists(target):
        os.rename(source, target)

for name in os.listdir(folder):
    if re.search(r'[\\:*?"<>|\r\n]', name):
        os.remove(os.path.join(folder, name))
