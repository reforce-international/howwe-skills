#!/usr/bin/env python3
"""Checks SKILL.md frontmatter against the rules claude.ai and Anthropic's directory apply.

- every skill folder has a SKILL.md, in UTF-8 without a byte order mark
- the frontmatter holds name and description, one line each, and nothing else
- name matches the skill's folder, in lowercase letters, digits and hyphens, at most 64 characters
- description is in single quotes, with each apostrophe in it written twice, so that YAML
  reads it as written whatever it holds; nothing else checks this, since Claude's own loader
  takes frontmatter that is not valid YAML
- the description has no angle brackets, which claude.ai reads as XML tags
- the description stays within 1024 characters
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIELD = re.compile(r"([\w-]+):[ \t]*(.*)")
NAME = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
SINGLE_QUOTED = re.compile(r"'((?:[^']|'')*)'")

errors = []
for folder in sorted(p for p in (ROOT / "plugin" / "skills").iterdir() if p.is_dir()):
    skill = folder / "SKILL.md"
    rel = skill.relative_to(ROOT)
    if not skill.is_file():
        errors.append(f"{rel}: missing")
        continue
    try:
        text = skill.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        errors.append(f"{rel}: not UTF-8")
        continue
    if text.startswith("\ufeff"):
        errors.append(f"{rel}: starts with a byte order mark, which skill uploads such as Copilot Studio's reject")
        continue
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        errors.append(f"{rel}: no frontmatter")
        continue
    fields = {}
    for line in m.group(1).split("\n"):
        field = FIELD.fullmatch(line)
        if not field:
            errors.append(f"{rel}: frontmatter line is not one field on one line: {line[:60]!r}")
        elif field.group(1) in fields:
            errors.append(f"{rel}: {field.group(1)} appears twice")
        else:
            fields[field.group(1)] = field.group(2).rstrip()
    extra = sorted(set(fields) - {"name", "description"})
    if extra:
        errors.append(f"{rel}: frontmatter holds {', '.join(extra)}; keep it to name and description")

    name = fields.get("name")
    if name is None:
        errors.append(f"{rel}: name missing")
    elif name != folder.name:
        errors.append(f"{rel}: name '{name}' does not match folder '{folder.name}'")
    elif not NAME.fullmatch(name) or len(name) > 64:
        errors.append(f"{rel}: name must be lowercase letters, digits and hyphens, at most 64 characters")

    if "description" not in fields:
        errors.append(f"{rel}: description missing")
        continue
    quoted = SINGLE_QUOTED.fullmatch(fields["description"])
    if not quoted:
        errors.append(f"{rel}: description must be in single quotes, with each apostrophe written twice")
        continue
    desc = quoted.group(1).replace("''", "'")
    if not desc.strip():
        errors.append(f"{rel}: description missing")
    if "<" in desc or ">" in desc:
        errors.append(f"{rel}: description contains < or >, which claude.ai rejects as XML tags")
    if len(desc) > 1024:
        errors.append(f"{rel}: description is {len(desc)} characters, over 1024")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("OK: skill frontmatter passes.")
