#!/usr/bin/env bash
# Binary assets (photos, launcher icons, Gradle wrapper jar) are stored as
# base64 text in encoded-assets/ so the repository can be pushed through
# text-only tooling. This script restores them to their real paths.
set -euo pipefail
cd "$(dirname "$0")/.."
for encoded in encoded-assets/*.b64; do
  name="$(basename "$encoded" .b64)"
  target="${name//__//}"
  mkdir -p "$(dirname "$target")"
  base64 --decode "$encoded" > "$target"
  echo "decoded $target"
done
