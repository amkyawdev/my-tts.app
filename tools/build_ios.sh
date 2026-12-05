#!/usr/bin/env bash
# Build an unsigned iOS IPA on macOS (Xcode 15+). Sideload it with
# AltStore/Sideloadly, which re-signs it with your Apple ID.
set -euo pipefail
cd "$(dirname "$0")/.."

flutter pub get
flutter build ios --release --no-codesign

rm -rf build/ios/Payload build/myanmar-tts-unsigned.ipa
mkdir -p build/ios/Payload
cp -R build/ios/iphoneos/Runner.app build/ios/Payload/
(cd build/ios && zip -qry ../myanmar-tts-unsigned.ipa Payload)

echo "built build/myanmar-tts-unsigned.ipa"
