#!/usr/bin/env bash
# Files that must stay identical in every place they are copied to:
# - Each skill is packaged on its own, so shared references are copied into every skill that
#   uses them. A reference file with the same name in several skills must be identical everywhere.
# - Anthropic's directory reads only plugin/, so plugin/ holds copies of LICENSE and NOTICE.
set -euo pipefail
cd "$(dirname "$0")/.."
status=0
for name in $(ls plugin/skills/*/references/ | grep '\.md$' | sort | uniq -d); do
  copies=(plugin/skills/*/references/"$name")
  for copy in "${copies[@]:1}"; do
    if ! cmp -s "${copies[0]}" "$copy"; then
      echo "Differs from ${copies[0]}: $copy"
      status=1
    fi
  done
done
for file in LICENSE NOTICE; do
  if ! cmp -s "$file" "plugin/$file"; then
    echo "Differs from $file: plugin/$file"
    status=1
  fi
done
[ "$status" -eq 0 ] && echo "OK: shared references and license copies are identical."
exit "$status"
