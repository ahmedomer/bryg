#!/bin/zsh
# Captures the app on the iPhone 6.9" and iPad 13" simulators and lays out the App Store screenshots.
#
# Usage:
#   scripts/app-store-screenshots.sh [output-folder]
#
# The output folder defaults to appstore/screenshots, which git ignores. Captures of the raw
# screens go to its `captures` subfolder. Simulators are found by name; set IPHONE or IPAD to
# use different ones, for example IPAD="iPad Pro 13-inch (M4)".
set -euo pipefail

cd "$(dirname "$0")/.."
output=${1:-appstore/screenshots}
captures="$output/captures"
iphone_name=${IPHONE:-iPhone 18 Pro Max}
ipad_name=${IPAD:-iPad Pro 13-inch (M5)}
tests=BRYGUITests/AppStoreScreenshots
derived_data=$(mktemp -d)
trap 'rm -rf "$derived_data"' EXIT

# Apple's marketing time, 9:41 on a Tuesday, given to the simulator in UTC.
status_time=$(date -u -r "$(date -j -f "%Y-%m-%d %H:%M:%S" "2024-01-09 09:41:00" +%s)" +%Y-%m-%dT%H:%M:%S.000Z)

udid_for() {
    xcrun simctl list devices available --json | python3 -c '
import json, sys
name = sys.argv[1]
devices = json.load(sys.stdin)["devices"]
udid = next((d["udid"] for runtime, ds in devices.items() if "iOS" in runtime for d in ds if d["name"] == name), None)
if udid is None:
    sys.exit(f"No available simulator named {name!r}")
print(udid)' "$1"
}

# Sets light or dark mode, then restarts the simulator: some simulator versions only apply the
# appearance at boot. The status bar override is set after the restart.
prepare() {
    local udid=$1 appearance=$2
    xcrun simctl ui "$udid" appearance "$appearance"
    xcrun simctl shutdown "$udid" 2>/dev/null || true
    xcrun simctl boot "$udid"
    xcrun simctl bootstatus "$udid" -b >/dev/null
    xcrun simctl status_bar "$udid" override --time "$status_time" --dataNetwork wifi --wifiMode active \
        --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
}

capture() {
    local udid=$1
    shift
    TEST_RUNNER_SCREENSHOTS="$PWD/$captures" xcodebuild test -quiet \
        -project BRYG.xcodeproj -scheme BRYG -destination "id=$udid" \
        -parallel-testing-enabled NO -derivedDataPath "$derived_data" CODE_SIGNING_ALLOWED=NO "$@"
}

mkdir -p "$captures"
for name in "$iphone_name" "$ipad_name"; do
    udid=$(udid_for "$name")
    echo "Capturing on $name"
    prepare "$udid" light
    capture "$udid" -only-testing:$tests/test1Play -only-testing:$tests/test2Boards \
        -only-testing:$tests/test3Close -only-testing:$tests/test4Win
    prepare "$udid" dark
    capture "$udid" -only-testing:$tests/test5Dark
    xcrun simctl ui "$udid" appearance light
    xcrun simctl status_bar "$udid" clear
done

swift scripts/app-store-screenshots.swift "$captures" "$output"
