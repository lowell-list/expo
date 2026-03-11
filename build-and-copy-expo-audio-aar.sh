#!/usr/bin/env bash
set -e

# -----------------------------------------------------------------------------
# Build expo-audio AAR only (no full Expo Go build).
#
# Run from repo root: ./build-and-copy-expo-audio-aar.sh
# -----------------------------------------------------------------------------

# -----------------------------------------------------------------------------
# Destination for the built AAR (edit this path)
# -----------------------------------------------------------------------------
AAR_DEST="/Users/lowelllist/Development/repos/pause-mobile/vendor/expo-audio-patched/expo.modules.audio-1.1.1.aar"

# -----------------------------------------------------------------------------
# Repo paths (script lives at repo root)
# -----------------------------------------------------------------------------
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AAR_DEST_DIR="$(dirname "$AAR_DEST")"
if [ ! -d "$AAR_DEST_DIR" ]; then
  echo "Error: Destination directory does not exist: $AAR_DEST_DIR"
  exit 1
fi
EXPO_GO_ANDROID="$REPO_ROOT/apps/expo-go/android"
EXPO_AUDIO_DIR="$REPO_ROOT/packages/expo-audio"
# Use the standard release AAR. Do not use local_aar_for_lint — that artifact can
# contain duplicate R.class entries, causing "already contains entry R.class cannot overwrite"
# when the consuming app runs AarToClassTransform (e.g. in pause-mobile).
AAR_SOURCE="$EXPO_AUDIO_DIR/android/build/outputs/aar/expo-audio-release.aar"

# Use Java 17 to build (important!)
if [ -n "$(command -v brew)" ]; then
  export JAVA_HOME="$(brew --prefix openjdk@17 2>/dev/null)/libexec/openjdk.jdk/Contents/Home"
fi
if [ -z "$JAVA_HOME" ] || [ ! -d "$JAVA_HOME" ]; then
  echo "Error: Java 17 not found. Install with: brew install openjdk@17"
  exit 1
fi

echo "Building expo-audio AAR only (:expo-audio:bundleReleaseAar)..."
cd "$EXPO_GO_ANDROID"
ANDROID_UNSIGNED=1 ./gradlew :expo-audio:bundleReleaseAar --quiet

if [ ! -f "$AAR_SOURCE" ]; then
  echo "Error: AAR was not produced at $AAR_SOURCE"
  exit 1
fi

cp "$AAR_SOURCE" "$AAR_DEST"
echo "Done. AAR copied to: $AAR_DEST"
