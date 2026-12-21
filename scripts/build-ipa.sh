#!/usr/bin/env bash
# Builds an unsigned Syncgram.ipa on macOS.
# Requires Xcode command line tools and XcodeGen (brew install xcodegen).
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "xcodegen not found: brew install xcodegen" >&2
  exit 1
fi

xcodegen generate

xcodebuild \
  -project Syncgram.xcodeproj \
  -scheme Syncgram \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

rm -rf Payload Syncgram.ipa
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/Syncgram.app Payload/
zip -qry Syncgram.ipa Payload

echo "done: $(pwd)/Syncgram.ipa"
