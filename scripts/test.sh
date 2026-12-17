#!/bin/bash
# Hands the job its folders and runs job/main.sh. Whatever the job writes to $OUT comes back, encrypted.
B="$RUNNER_TEMP/build"
export UDID OUT="$RUNNER_TEMP/results" JOB_DIR="$RUNNER_TEMP/job" PRODUCTS="$B/Products"
export PATH="$B/axe:$PATH"
XCTESTRUN=$(ls "$PRODUCTS"/*.xctestrun 2>/dev/null | head -1)
APP=$(ls -d "$PRODUCTS"/Debug-iphonesimulator/*.app | grep -v Runner | head -1)
BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")
export XCTESTRUN APP BUNDLE_ID
unset GITHUB_TOKEN GH_TOKEN PASS
xcrun simctl install "$UDID" "$APP" || exit 3
cd "$JOB_DIR" && bash ./main.sh
