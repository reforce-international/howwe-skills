#!/usr/bin/env bash
# Builds one zip per skill, dist/skills/<skill>.zip, for uploading a single skill by hand,
# as Copilot Studio and ChatGPT's own Skills take them. Each vendor's package is built
# by the build script in that vendor's folder.
set -euo pipefail
cd "$(dirname "$0")/.."
out=dist/skills
rm -rf "$out" && mkdir -p "$out"
for dir in skills/*/; do
  name=$(basename "$dir")
  (cd skills && zip -qr "../$out/${name}.zip" "$name" -x '*.DS_Store')
  echo "$out/${name}.zip"
done
