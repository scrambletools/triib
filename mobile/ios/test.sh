#!/bin/bash
# Tries the app in a simulator against two pretend triibs: test.sh APP SHOTS iPhone|iPad; needs xcodegen.
set -euo pipefail

kind=${3:?usage: test.sh APP SHOTS iPhone|iPad}
app=$(cd "$1" && pwd)
mkdir -p "$2"
shots=$(cd "$2" && pwd)
cd "$(dirname "$0")"
work=$(mktemp -d)
cargo build --quiet --manifest-path ../../Cargo.toml -p triib-link --example bench --target-dir "$work/bench"
"$work/bench/debug/examples/bench" "Studio Mac" 0 "$work/studio.pem" >"$shots/$kind-studio.txt" 2>&1 &
studio=$!
"$work/bench/debug/examples/bench" "Stage rack" 0 "$work/stage.pem" >"$shots/$kind-stage.txt" 2>&1 &
stage=$!
trap 'kill $studio $stage' EXIT
cp -R ui "$work/ui"
xcodegen generate --quiet --spec "$work/ui/project.yml"
xcodebuild build-for-testing -quiet -project "$work/ui/Touch.xcodeproj" -scheme Touch \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$work/touch"

read -r runtime model < <(xcrun simctl list runtimes -j | python3 -c '
import json, re, sys
found = [r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and r["platform"] == "iOS"]
found.sort(key=lambda r: [int(n) for n in r["version"].split(".")])
types = found[-1]["supportedDeviceTypes"]
name = re.compile(r"iPhone (\d+) Pro$" if sys.argv[1] == "iPhone" else r"iPad Pro 13-inch \(M(\d+)\)")
named = [(int(name.match(t["name"])[1]), t["identifier"]) for t in types if name.match(t["name"])]
print(found[-1]["identifier"], max(named)[1] if named else [t["identifier"] for t in types if t["productFamily"] == sys.argv[1]][-1])' "$kind")

device=$(xcrun simctl create "triib-$kind" "$model" "$runtime")
echo "== $kind $device, $runtime"
xcrun simctl bootstatus "$device" -b >/dev/null
xcrun simctl install "$device" "$app"
passed=
TEST_RUNNER_KIND=$kind TEST_RUNNER_SHOTS=$shots \
    xcodebuild test-without-building -project "$work/ui/Touch.xcodeproj" -scheme Touch \
    -destination "id=$device" -derivedDataPath "$work/touch" >"$shots/$kind.log" 2>&1 && passed=1
grep -E "^SHOWN|error:|Test Case.*(passed|failed)" "$shots/$kind.log" | cut -c1-3000 || true
if [ -z "$passed" ]; then
    tail -n 30 "$shots/$kind-studio.txt" "$shots/$kind-stage.txt"
    xcrun simctl spawn "$device" log show --last 3m --style compact \
        --predicate 'process == "triib" OR eventMessage CONTAINS "run.triib"' >"$shots/$kind-system.txt" 2>&1 || true
    tail -n 60 "$shots/$kind-system.txt" | cut -c1-300
fi
xcrun simctl shutdown "$device"
cp "$HOME"/Library/Logs/DiagnosticReports/triib* "$shots/" 2>/dev/null || true
[ "$passed" ]
