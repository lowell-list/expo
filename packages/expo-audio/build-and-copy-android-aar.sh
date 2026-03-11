#!/usr/bin/env bash
set -e

# -----------------------------------------------------------------------------
# Destination for the built AAR (edit this path)
# -----------------------------------------------------------------------------
AAR_DEST="/Users/lowelllist/Development/repos/pause-mobile/vendor/expo-audio-patched/expo.modules.audio-1.1.1.aar"

# -----------------------------------------------------------------------------
# Repo paths (relative to this script)
# -----------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AAR_DEST_DIR="$(dirname "$AAR_DEST")"
if [ ! -d "$AAR_DEST_DIR" ]; then
  echo "Error: Destination directory does not exist: $AAR_DEST_DIR"
  exit 1
fi
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
EXPO_GO_ANDROID="$REPO_ROOT/apps/expo-go/android"
AAR_SOURCE="$SCRIPT_DIR/android/build/intermediates/local_aar_for_lint/release/out.aar"

# Use Java 21 for Gradle (required by expo-go build)
if [ -n "$(command -v brew)" ]; then
  export JAVA_HOME="$(brew --prefix openjdk@21 2>/dev/null)/libexec/openjdk.jdk/Contents/Home"
fi
if [ -z "$JAVA_HOME" ] || [ ! -d "$JAVA_HOME" ]; then
  echo "Error: Java 21 not found. Install with: brew install openjdk@21"
  exit 1
fi

echo "Building expo-audio AAR (this runs the full Expo Go Android build)..."
cd "$EXPO_GO_ANDROID"
ANDROID_UNSIGNED=1 ./gradlew assembleMobileRelease --quiet

if [ ! -f "$AAR_SOURCE" ]; then
  echo "Error: AAR was not produced at $AAR_SOURCE"
  exit 1
fi

cp "$AAR_SOURCE" "$AAR_DEST"
echo "Done. AAR copied to: $AAR_DEST"
