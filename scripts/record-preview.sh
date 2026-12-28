#!/bin/bash
# Records the App Store preview footage on a local simulator (Debug build, autopilot on).
# Usage: scripts/record-preview.sh   -> Marketing/app-store/preview-raw/tr.mov and en.mov
set -euo pipefail
cd "$(dirname "$0")/.."
DEVICE="${DEVICE:-iPhone 16 Pro Max}"
SIM=$(xcrun simctl list devices available -j | python3 -c "
import json,sys
for rt,ds in json.load(sys.stdin)['devices'].items():
    for d in ds:
        if d['name']=='$DEVICE' and d.get('isAvailable'): print(d['udid']); sys.exit()
")
test -n "$SIM"
xcrun simctl boot "$SIM" 2>/dev/null || true
xcrun simctl bootstatus "$SIM" -b
open -a Simulator
xcrun simctl status_bar "$SIM" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3
xcodebuild build -project Goruldu.xcodeproj -scheme Goruldu -configuration Debug \
  -destination "id=$SIM" -derivedDataPath build/preview CODE_SIGNING_ALLOWED=NO -quiet
APP=$(ls -d build/preview/Build/Products/Debug-iphonesimulator/*.app | head -1)
BID=$(/usr/libexec/PlistBuddy -c "Print CFBundleIdentifier" "$APP/Info.plist")
OUT=Marketing/app-store/preview-raw
mkdir -p "$OUT"
for L in tr en; do
  if [ "$L" = tr ]; then LOC=tr_TR; else LOC=en_US; fi
  xcrun simctl uninstall "$SIM" "$BID" || true
  xcrun simctl install "$SIM" "$APP"
  xcrun simctl io "$SIM" recordVideo --codec=h264 --force "$OUT/$L.mov" &
  REC=$!
  sleep 2
  xcrun simctl launch "$SIM" "$BID" -previewDemo YES -goruldu.language "$L" -AppleLanguages "($L)" -AppleLocale "$LOC"
  sleep 26
  kill -INT $REC; wait $REC || true
  xcrun simctl terminate "$SIM" "$BID" || true
done
ls -la "$OUT"
