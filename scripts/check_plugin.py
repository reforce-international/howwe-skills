#!/usr/bin/env python3
"""Checks that plugin/ holds the Claude plugin and nothing else.

Anthropic's directory checks every file in the plugin's folder: its portal takes no scripts
from a publisher that is not verified, and holds code that reads credentials for review.
`claude plugin validate` checks neither.

- the marketplace's one plugin is ./plugin, and plugin/.claude-plugin/plugin.json exists
- every file tracked in plugin/ is Markdown, JSON, YAML or PNG, or LICENSE or NOTICE
- none of them is executable or a symbolic link

It reads the files from git's index, since the directory reads the repository on GitHub.
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SUFFIXES = {".md", ".json", ".yaml", ".png"}
NAMES = {"LICENSE", "NOTICE"}
REGULAR_FILE = "100644"

errors = []
marketplace = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text())
sources = [plugin.get("source") for plugin in marketplace.get("plugins", [])]
if sources != ["./plugin"]:
    errors.append(f".claude-plugin/marketplace.json: plugin sources are {sources}, not ['./plugin']")
if not (ROOT / "plugin" / ".claude-plugin" / "plugin.json").is_file():
    errors.append("plugin/.claude-plugin/plugin.json is missing")

listing = subprocess.run(
    ["git", "ls-files", "-z", "--stage", "--", "plugin"], cwd=ROOT, capture_output=True, text=True, check=True
).stdout
for entry in filter(None, listing.split("\0")):
    meta, path = entry.split("\t", 1)
    mode, p = meta.split()[0], Path(path)
    if p.suffix not in SUFFIXES and p.name not in NAMES:
        errors.append(f"{path}: not a file type the plugin holds; keep scripts and other files outside plugin/")
    elif mode != REGULAR_FILE:
        errors.append(f"{path}: mode {mode}; files in plugin/ are neither executable nor symbolic links")

if not listing:
    errors.append("git tracks no files in plugin/")
if errors:
    print("\n".join(errors))
    sys.exit(1)
print("OK: plugin/ holds only the plugin's files.")
