#!/usr/bin/env bash
# Builds the Microsoft 365 app package for the Copilot connector: dist/microsoft/howwe.zip.
# The archive root is microsoft/package/ (manifest.json, color.png, outline.png). With --with-skills
# it also holds skills/, each declared in the manifest's agentSkills.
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
cp -R microsoft/package/. "$stage/"
if $with_skills; then
  cp -R skills "$stage/"
  python3 - "$stage" <<'EOF'
import json, sys
from pathlib import Path
stage = Path(sys.argv[1])
manifest = json.loads((stage / "manifest.json").read_text())
manifest["agentSkills"] = [{"folder": f"./skills/{d.name}"} for d in sorted((stage / "skills").iterdir()) if (d / "SKILL.md").is_file()]
(stage / "manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")
EOF
fi
python3 -m json.tool "$stage/manifest.json" >/dev/null
if grep -q 'REPLACE-WITH-OAUTH-CLIENT-REGISTRATION-ID' "$stage/manifest.json"; then
  echo "warning: manifest.json still has the placeholder referenceId; see microsoft/README.md before uploading" >&2
fi
(cd "$stage" && zip -qr ../howwe.zip . -x '*.DS_Store')
echo "$out/howwe.zip"
