#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-device}" in
  device) sdk=iphoneos; destination="generic/platform=iOS" ;;
  simulator) sdk=iphonesimulator; destination="generic/platform=iOS Simulator" ;;
  *) exit 2 ;;
esac
out="$PWD/output/$sdk"
mkdir -p "$out"
xcodebuild -project ios/App/App.xcodeproj -scheme App -configuration Release -destination "$destination" -derivedDataPath "$out" CODE_SIGNING_ALLOWED=NO build
app="$out/Build/Products/Release-$sdk/App.app"
test -s "$app/public/index.html"
test -x "$app/App"
if [[ "$sdk" == iphoneos ]]; then
  temp=$(mktemp -d)
  mkdir "$temp/Payload"
  ditto "$app" "$temp/Payload/App.app"
  ditto -c -k --keepParent "$temp/Payload" "$out/PrismMusic-1.3-unsigned.ipa"
  unzip -tq "$out/PrismMusic-1.3-unsigned.ipa"
else
  ditto -c -k --keepParent "$app" "$out/PrismMusic-simulator.zip"
fi
