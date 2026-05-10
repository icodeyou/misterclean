#!/bin/bash
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

FLUTTER_DIR="$HOME/flutter"

if [ ! -f "$FLUTTER_DIR/bin/flutter" ]; then
  echo "Fetching latest stable Flutter version..."
  RELEASES_JSON=$(curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json")

  ARCHIVE=$(echo "$RELEASES_JSON" | python3 -c "
import json, sys
data = json.load(sys.stdin)
stable_hash = data['current_release']['stable']
release = next(r for r in data['releases'] if r['hash'] == stable_hash)
print(release['archive'])
")

  echo "Downloading Flutter: $ARCHIVE"
  curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/$ARCHIVE" -o /tmp/flutter.tar.xz
  tar xf /tmp/flutter.tar.xz -C "$HOME"
  rm /tmp/flutter.tar.xz
  echo "Flutter installed."
fi

export PATH="$FLUTTER_DIR/bin:$PATH"
echo "export PATH=\"$FLUTTER_DIR/bin:\$PATH\"" >> "$CLAUDE_ENV_FILE"

# Allow git to work in Flutter's directory and the project when running as root
git config --global --add safe.directory "$FLUTTER_DIR" 2>/dev/null || true
git config --global --add safe.directory "$CLAUDE_PROJECT_DIR" 2>/dev/null || true

echo "Running flutter pub get..."
cd "$CLAUDE_PROJECT_DIR"
"$FLUTTER_DIR/bin/flutter" pub get
echo "Dependencies installed."
