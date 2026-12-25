#!/usr/bin/env bash
# Build the Flutter web app in a Vercel build container.
#
# Vercel does not ship Flutter by default. This script installs the current
# stable SDK into /tmp (never into the repository), then builds the same web
# output used by the normal Flutter workflows. No generated files are committed.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SDK_DIR="/tmp/vdp-flutter-sdk"
RELEASES_JSON="/tmp/vdp-flutter-releases.json"
SDK_ARCHIVE="/tmp/vdp-flutter-sdk.tar.xz"

if [[ ! -x "$SDK_DIR/bin/flutter" ]]; then
  rm -rf "$SDK_DIR" "$RELEASES_JSON" "$SDK_ARCHIVE"
  curl -fsSL --retry 3 \
    https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json \
    -o "$RELEASES_JSON"

  SDK_URL="$(python3 - "$RELEASES_JSON" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)
stable_hash = data["current_release"]["stable"]
release = next(
    item for item in data["releases"]
    if item["hash"] == stable_hash and item["channel"] == "stable"
)
print(f"{data['base_url']}/{release['archive']}")
PY
)"
  curl -fsSL --retry 3 "$SDK_URL" -o "$SDK_ARCHIVE"
  mkdir -p "$SDK_DIR"
  tar -xJf "$SDK_ARCHIVE" -C "$SDK_DIR" --strip-components=1
fi

export PATH="$SDK_DIR/bin:$PATH"
# The archive can be extracted with a different uid on Vercel's build
# container. Trust only this temporary SDK path, not the whole filesystem.
git config --global --add safe.directory "$SDK_DIR"
flutter config --no-analytics
mkdir -p assets/animations assets/audio assets/data
flutter pub get
flutter build web --release --base-href "/"
