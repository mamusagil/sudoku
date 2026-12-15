#!/bin/sh
# Xcode Cloud: Flutter SDK + ios/Flutter/ephemeral before package resolution / xcodebuild.
# https://docs.flutter.dev/deployment/cd#xcode-cloud

set -e

cd "${CI_PRIMARY_REPOSITORY_PATH:?CI_PRIMARY_REPOSITORY_PATH is required}"

FLUTTER_HOME="${FLUTTER_HOME:-$HOME/flutter}"

echo "=== [ci_post_clone] Installing Flutter SDK (stable) ==="
if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "$FLUTTER_HOME"
fi
export PATH="$FLUTTER_HOME/bin:$PATH"

flutter --version
flutter precache --ios

echo "=== [ci_post_clone] flutter pub get ==="
flutter pub get

echo "=== [ci_post_clone] ios Generated.xcconfig (no codesign) ==="
flutter build ios --config-only --release --no-codesign

PLUGIN_PKG="ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift"
if [ ! -f "$PLUGIN_PKG" ]; then
  echo "error: missing $PLUGIN_PKG" >&2
  exit 1
fi

if [ -f "ios/Podfile" ]; then
  echo "=== [ci_post_clone] CocoaPods ==="
  if ! command -v pod >/dev/null 2>&1; then
    HOMEBREW_NO_AUTO_UPDATE=1 brew install cocoapods
  fi
  (cd ios && pod install)
fi

echo "=== [ci_post_clone] finished OK ==="