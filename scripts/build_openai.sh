#!/usr/bin/env bash
# Builds the plugin ZIP for the OpenAI Plugin Directory (ChatGPT and Codex): dist/howwe-openai.zip.
# It holds openai/ (plugin.json, mcp.json, assets/) at the archive root. With --with-skills it also
# holds skills/, which is how the skills join the listing in a later version.
# Never add scripts to it: a plugin that runs local programs is listed as desktop only.
set -euo pipefail
cd "$(dirname "$0")/.."
with_skills=false
case "${1:-}" in
  "") ;;
  --with-skills) with_skills=true ;;
  *) echo "usage: $0 [--with-skills]" >&2; exit 2 ;;
esac
stage=dist/openai
rm -rf "$stage" dist/howwe-openai.zip && mkdir -p "$stage"
cp -R openai/. "$stage/"
if $with_skills; then cp -R skills "$stage/"; fi
python3 -m json.tool "$stage/plugin.json" >/dev/null
python3 -m json.tool "$stage/mcp.json" >/dev/null
(cd "$stage" && zip -qr ../howwe-openai.zip . -x '*.DS_Store')
echo dist/howwe-openai.zip
