#!/usr/bin/env bash
# Builds the plugin ZIP for the OpenAI Plugin Directory (ChatGPT and Codex): dist/openai/howwe.zip.
# The archive root is openai/package/ (plugin.json, mcp.json, assets/) plus the repository's
# LICENSE and NOTICE. With --with-skills it also holds skills/, which is how the skills join
# the listing in a later version. It copies only the files git tracks; see copy_tracked.sh.
# Never add scripts to it: a plugin that runs local programs is listed as desktop only.
set -euo pipefail
cd "$(dirname "$0")/.."
with_skills=false
case "${1:-}" in
  "") ;;
  --with-skills) with_skills=true ;;
  *) echo "usage: $0 [--with-skills]" >&2; exit 2 ;;
esac
out=dist/openai
stage="$out/package"
rm -rf "$out" && mkdir -p "$stage"
bash scripts/copy_tracked.sh openai/package "$stage"
cp LICENSE NOTICE "$stage/"
if $with_skills; then bash scripts/copy_tracked.sh plugin/skills "$stage/skills"; fi
python3 -m json.tool "$stage/plugin.json" >/dev/null
python3 -m json.tool "$stage/mcp.json" >/dev/null
(cd "$stage" && zip -qr ../howwe.zip .)
echo "$out/howwe.zip"
