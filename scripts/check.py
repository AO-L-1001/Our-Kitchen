"""Run from any directory with Python 3.10+ and PyYAML 6."""
import json
import plistlib
import re
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def load(path):
    return yaml.safe_load((ROOT / path).read_text(encoding="utf8"))


project = load("project.yml")
targets = project["targets"]
app = project["name"]
require(app + "Tests" in project["schemes"][app]["test"]["targets"], "Missing test scheme")
groups = []
for name, spec in targets.items():
    for src in spec["sources"]:
        require((ROOT / src["path"]).exists(), f"Missing source {src}")
    for dep in spec.get("dependencies", []):
        if "package" in dep:
            require(dep["package"] in project["packages"], f"Unknown package {dep}")
        if "target" in dep:
            require(dep["target"] in targets, f"Unknown target {dep}")
    for kind in ("info", "entitlements"):
        if kind not in spec:
            continue
        path = ROOT / spec[kind]["path"]
        values = plistlib.loads(path.read_bytes())
        if kind == "entitlements":
            key = "com.apple.security.application-groups"
            group = spec[kind]["properties"][key]
            require(group and values[key] == group, f"App Group mismatch in {path}")
            groups.append(group)
    if spec["type"] == "app-extension":
        bundle = "PRODUCT_BUNDLE_IDENTIFIER"
        prefix = targets[app]["settings"]["base"][bundle]
        require(spec["settings"]["base"][bundle].startswith(prefix + "."), "Extension bundle ID")
    files = list((ROOT / name).rglob("*.swift"))
    require(files, f"Missing Swift files for {name}")
    print(name, len(files), "Swift files")
require(len(groups) == 2 and groups[0] == groups[1], "App and extension must share a group")
for path in (ROOT / app).rglob("*.json"):
    data = json.loads(path.read_bytes())
    if path.name == "Contents.json":
        for image in data.get("images", []):
            if "filename" in image:
                require((path.parent / image["filename"]).is_file(), f"Missing asset in {path}")
entry = (ROOT / app / "App" / (app + "App.swift")).read_text()
require("removeItem(" not in entry and "deleteStoreFiles" not in entry, "Startup deletes data")
for doc, pattern, count in (("PRD", r"^\| AC-(\d+) ", 12), ("ROADMAP", r"^\| R(\d+) ", 32)):
    ids = re.findall(pattern, (ROOT / "docs" / (doc + ".md")).read_text(), re.M)
    require(ids == [f"{i:02}" for i in range(1, count + 1)], f"Missing or duplicate IDs in {doc}")
require("Copyright (c) 2026 Abhishek Biju" in (ROOT / "docs/upstream/LICENSE").read_text(), "MIT notice")
print("Static checks passed. Run scripts/test-ios.sh on macOS to build and test.")
