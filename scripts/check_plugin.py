#!/usr/bin/env python3
"""Checks that plugin/ holds the Claude plugin and nothing else.

Anthropic's directory checks every file in the plugin's folder: its portal takes no scripts
from a publisher that is not verified, and holds code that reads credentials for review.
`claude plugin validate` checks neither, and takes hooks, commands and local MCP servers that
run programs on the user's computer. The plugin is skills and one remote MCP server, so:

- the marketplace's one plugin is ./plugin
- plugin/ holds only the plugin's layout: README.md, LICENSE, NOTICE, .mcp.json,
  .claude-plugin/plugin.json and icon.png, and per skill SKILL.md, references/*.md and
  agents/openai.yaml; none of them executable or a symbolic link
- plugin.json holds only descriptive fields, so it declares no hooks, commands, agents or
  servers of its own
- .mcp.json holds the Howwe MCP server and nothing else, since Claude Code fills environment
  variables into its fields

It reads plugin/ from git's index, since the directory reads the repository on GitHub.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LAYOUT = re.compile(
    r"plugin/(README\.md|LICENSE|NOTICE|\.mcp\.json|\.claude-plugin/(plugin\.json|icon\.png)"
    r"|skills/[a-z0-9-]+/(SKILL\.md|references/[a-z0-9-]+\.md|agents/openai\.yaml))"
)
REGULAR_FILE = "100644"
HOWWE_MCP = {"type": "http", "url": "https://api.howwe.io/v1/mcp"}
PLUGIN_FIELDS = {
    "name", "version", "description", "author", "homepage", "repository", "license", "keywords",
    "privacyPolicyUrl", "termsOfServiceUrl",
}


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, encoding="utf-8", check=True).stdout


def staged_json(path, errors):
    try:
        return json.loads(git("show", f":{path}"))
    except (subprocess.CalledProcessError, UnicodeDecodeError, json.JSONDecodeError) as e:
        errors.append(f"{path}: missing or not JSON ({e.__class__.__name__})")
        return None


errors = []
marketplace = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text(encoding="utf-8"))
sources = [plugin.get("source") for plugin in marketplace.get("plugins", [])]
if sources != ["./plugin"]:
    errors.append(f".claude-plugin/marketplace.json: plugin sources are {sources}, not ['./plugin']")

tracked = {}
for entry in filter(None, git("ls-files", "-z", "--stage", "--", "plugin").split("\0")):
    meta, path = entry.split("\t", 1)
    tracked[path] = meta.split()[0]
if not tracked:
    errors.append("git tracks no files in plugin/")
for path, mode in sorted(tracked.items()):
    if not LAYOUT.fullmatch(path):
        errors.append(f"{path}: not part of the plugin's layout; keep scripts and other files outside plugin/")
    elif mode != REGULAR_FILE:
        errors.append(f"{path}: mode {mode}; files in plugin/ are neither executable nor symbolic links")

manifest = staged_json("plugin/.claude-plugin/plugin.json", errors)
if manifest is not None and not isinstance(manifest, dict):
    errors.append("plugin/.claude-plugin/plugin.json: not a JSON object")
elif manifest is not None:
    for field in sorted(set(manifest) - PLUGIN_FIELDS):
        errors.append(f"plugin/.claude-plugin/plugin.json: {field} is not a descriptive field; the plugin "
                      "declares no hooks, commands, agents or servers of its own. If the field only "
                      "describes the plugin, add it to PLUGIN_FIELDS in scripts/check_plugin.py")

servers = staged_json("plugin/.mcp.json", errors)
if servers is not None and servers != {"mcpServers": {"howwe": HOWWE_MCP}}:
    errors.append(f"plugin/.mcp.json: must hold only the Howwe MCP server, {json.dumps({'howwe': HOWWE_MCP})}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("OK: plugin/ holds only the plugin's files.")
