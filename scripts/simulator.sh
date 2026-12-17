#!/bin/bash
# Creates and boots the Simulator the job asked for. job/device.env holds DEVICE and OS.
set -euo pipefail
. "$RUNNER_TEMP/job/device.env"
export DEVICE OS
sudo xcode-select -s "$(ls -d /Applications/Xcode_27.0*.app | head -1)"
xcodebuild -version
RT=$(xcrun simctl list runtimes -j | python3 -c "import json,os,sys; print([r['identifier'] for r in json.load(sys.stdin)['runtimes'] if r['isAvailable'] and r['name'].startswith('iOS') and r['version'].startswith(os.environ['OS'])][0])")
TYPE=$(xcrun simctl list devicetypes -j | python3 -c "import json,os,sys; print([t['identifier'] for t in json.load(sys.stdin)['devicetypes'] if t['name']==os.environ['DEVICE']][0])")
UDID=$(xcrun simctl create test "$TYPE" "$RT")
echo "UDID=$UDID" >> "$GITHUB_ENV"
echo "$DEVICE $RT $UDID"
defaults write com.apple.iphonesimulator ConnectHardwareKeyboard -bool false
xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b | tail -2
