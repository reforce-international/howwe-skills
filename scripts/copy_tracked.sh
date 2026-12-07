#!/usr/bin/env bash
# Copies the files git tracks in a folder, as they are in the working tree, into another folder.
# The builds use it instead of cp -R, so that a file git does not track, such as a stray script,
# notes or .DS_Store, never goes into a package without being checked and reviewed. It takes
# regular files only and stops at a symbolic link, which cp would follow to a file outside.
# Usage: scripts/copy_tracked.sh <folder> <destination>, with paths from the repository root.
set -euo pipefail
cd "$(dirname "$0")/.."
if [ $# -ne 2 ]; then echo "usage: $0 <folder> <destination>" >&2; exit 2; fi
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "$0: the builds copy the files git tracks, so they need a git clone of the repository" >&2
  exit 1
fi
src=${1%/}
dest=$2
if [ ! -d "$src" ]; then echo "$0: $src is not a folder" >&2; exit 1; fi
mkdir -p "$dest"
copied=0
# git -C lists the paths relative to the folder, with each one's mode in the index.
while IFS= read -r -d '' entry; do
  mode=${entry%% *}
  rel=${entry#*$'\t'}
  case $mode in
    100644|100755) ;;
    *) echo "$0: $src/$rel has mode $mode in git; packages take regular files only" >&2; exit 1 ;;
  esac
  if [ -L "$src/$rel" ]; then
    echo "$0: $src/$rel is a symbolic link; packages take regular files only" >&2
    exit 1
  fi
  mkdir -p "$dest/$(dirname "$rel")"
  cp "$src/$rel" "$dest/$rel"
  copied=$((copied + 1))
done < <(git -C "$src" ls-files --stage -z)
if [ "$copied" -eq 0 ]; then echo "$0: git tracks no files in $src" >&2; exit 1; fi
