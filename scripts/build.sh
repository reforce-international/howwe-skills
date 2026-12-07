#!/usr/bin/env bash
# Builds one zip per skill, dist/skills/<skill>.zip, for uploading a single skill by hand,
# as Copilot Studio and ChatGPT's own Skills take them. Each zip holds the skill's folder,
# with the repository's LICENSE and NOTICE inside it, since a skill travels on its own.
# They are named LICENSE.txt and NOTICE.txt because skill uploads such as Microsoft's take
# files by type, from the extension. Each vendor's package is built by the build script in
# that vendor's folder.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/dist/skills"
rm -rf "$out" && mkdir -p "$out"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
for dir in plugin/skills/*/; do
  name=$(basename "$dir")
  cp -R "plugin/skills/$name" "$stage/"
  cp LICENSE "$stage/$name/LICENSE.txt"
  cp NOTICE "$stage/$name/NOTICE.txt"
  (cd "$stage" && zip -qr "$out/${name}.zip" "$name" -x '*.DS_Store')
  echo "dist/skills/${name}.zip"
done
