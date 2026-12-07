#!/usr/bin/env bash
# Builds one zip per skill, dist/skills/<skill>.zip, for uploading a single skill by hand,
# as Copilot Studio and ChatGPT's own Skills take them. Each zip holds the skill's folder,
# with the repository's LICENSE and NOTICE inside it, since a skill travels on its own.
# They are named LICENSE.txt and NOTICE.txt because skill uploads such as Microsoft's take
# files by type, from the extension. Each vendor's package is built by the build script in
# that vendor's folder. Every build copies only the files git tracks; see copy_tracked.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
out="$PWD/dist/skills"
rm -rf "$out" && mkdir -p "$out"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
names=$(git ls-files -- 'plugin/skills/*/SKILL.md' | cut -d/ -f3 | sort -u)
if [ -z "$names" ]; then echo "$0: git tracks no skills in plugin/skills" >&2; exit 1; fi
for name in $names; do
  bash scripts/copy_tracked.sh "plugin/skills/$name" "$stage/$name"
  cp LICENSE "$stage/$name/LICENSE.txt"
  cp NOTICE "$stage/$name/NOTICE.txt"
  (cd "$stage" && zip -qr "$out/${name}.zip" "$name")
  echo "dist/skills/${name}.zip"
done
