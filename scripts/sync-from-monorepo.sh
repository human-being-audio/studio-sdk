#!/usr/bin/env bash
# Syncs shared studio primitives from a clean checkout of human-being-audio into studio-sdk,
# preserving studio-sdk's standalone CMake helpers.
#
# Usage:
#   ./scripts/sync-from-monorepo.sh /path/to/human-being-audio
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 /path/to/human-being-audio" >&2
  exit 2
fi

SRC="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -d "$SRC/modules" ] || [ ! -d "$SRC/cmake" ]; then
  echo "Error: $SRC does not look like a human-being-audio checkout" >&2
  exit 1
fi

rsync -a --delete \
  --exclude='StandaloneProduct.cmake' \
  --exclude='StandaloneProduct.h.in' \
  --exclude='FetchModel.cmake' \
  --exclude='standalone-presets.json' \
  --exclude='.DS_Store' \
  "$SRC/cmake/" "$ROOT/cmake/"

rsync -a --delete --exclude='.DS_Store' "$SRC/modules/" "$ROOT/modules/"
rsync -a --delete --exclude='.DS_Store' "$SRC/design/studio/" "$ROOT/design/studio/"

echo "Synced cmake/, modules/, and design/studio/ from $SRC."
echo "Run 'git -C \"$ROOT\" status' to inspect changes."
