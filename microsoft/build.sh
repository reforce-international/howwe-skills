#!/usr/bin/env bash
# Builds the Microsoft 365 app package for the Copilot connector: dist/microsoft/howwe.zip.
# The archive root is microsoft/package/ (manifest.json, color.png, outline.png). With --with-skills
# it also holds skills/, each declared in the manifest's agentSkills, without the ChatGPT
# metadata in each skill's agents/, since the package holds only what its manifest declares.
# The build stops if the package holds anything else. It copies only the files git tracks;
# see copy_tracked.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
with_skills=false
case "${1:-}" in
  "") ;;
  --with-skills) with_skills=true ;;
  *) echo "usage: $0 [--with-skills]" >&2; exit 2 ;;
esac
out=dist/microsoft
stage="$out/package"
rm -rf "$out" && mkdir -p "$stage"
bash scripts/copy_tracked.sh microsoft/package "$stage"
if $with_skills; then
  bash scripts/copy_tracked.sh plugin/skills "$stage/skills"
  rm -rf "$stage"/skills/*/agents
  python3 - "$stage" <<'PY'
import json, sys
from pathlib import Path
stage = Path(sys.argv[1])
manifest = json.loads((stage / "manifest.json").read_text(encoding="utf-8"))
manifest["agentSkills"] = [{"folder": f"./skills/{d.name}"} for d in sorted((stage / "skills").iterdir())]
(stage / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
fi
python3 - "$stage" <<'PY'
import json, sys
from pathlib import Path
stage = Path(sys.argv[1])
manifest = json.loads((stage / "manifest.json").read_text(encoding="utf-8"))
declared = {"manifest.json", *manifest["icons"].values()}
folders = [skill["folder"].removeprefix("./") for skill in manifest.get("agentSkills", [])]
stray = [
    rel for rel in sorted(p.relative_to(stage).as_posix() for p in stage.rglob("*") if p.is_file())
    if rel not in declared and not any(rel.startswith(folder + "/") for folder in folders)
]
missing = [folder for folder in folders if not (stage / folder / "SKILL.md").is_file()]
if stray or missing:
    print("The package must hold only what its manifest declares:", file=sys.stderr)
    for rel in stray:
        print(f"  not declared: {rel}", file=sys.stderr)
    for folder in missing:
        print(f"  declared skill without SKILL.md: {folder}", file=sys.stderr)
    sys.exit(1)
PY
(cd "$stage" && zip -qr ../howwe.zip .)
echo "$out/howwe.zip"
