#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
XCODEGEN_BIN="${XCODEGEN_BIN:-xcodegen}"

if ! command -v "$XCODEGEN_BIN" >/dev/null 2>&1; then
  echo "XcodeGen not found. Install via: brew install xcodegen"
  echo "Or download from https://github.com/yonaskolb/XcodeGen/releases"
  exit 1
fi

cd "$ROOT_DIR"
"$XCODEGEN_BIN" generate
echo "Generated $ROOT_DIR/WorkoutPoster.xcodeproj"
