#!/bin/bash
# Takes the App Store's iPhone and iPad pictures in simulators: store-pictures.sh APP ANSWERS OUT; needs xcodegen and ImageMagick.
set -euo pipefail

app=$(cd "${1:?usage: store-pictures.sh APP ANSWERS OUT}" && pwd)
answers=$(realpath "${2:?}")
mkdir -p "${3:?}"
out=$(cd "$3" && pwd)
cd "$(dirname "$0")"
work=$(mktemp -d)
cargo build --quiet --manifest-path ../../Cargo.toml -p triib-link --example bench --target-dir "$work/bench"
"$work/bench/debug/examples/bench" "Stage Mac" 0 "$work/mac" "$answers" >"$work/mac.txt" 2>&1 &
mac=$!
trap 'kill $mac' EXIT
cp -R ui "$work/ui"
xcodegen generate --quiet --spec "$work/ui/project.yml"
xcodebuild build-for-testing -quiet -project "$work/ui/Touch.xcodeproj" -scheme Touch \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$work/touch"

take() {
    local kind=$1 name=$2 size=$3 runtime model device home
    read -r runtime model < <(xcrun simctl list runtimes -j | python3 -c '
import json, re, sys
found = [r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"] and r["platform"] == "iOS"]
found.sort(key=lambda r: [int(n) for n in r["version"].split(".")])
name = re.compile(sys.argv[1])
named = [(int(m[1]), t["identifier"]) for t in found[-1]["supportedDeviceTypes"] if (m := name.fullmatch(t["name"]))]
print(found[-1]["identifier"], max(named)[1])' "$name")
    device=$(xcrun simctl create "store-$kind" "$model" "$runtime")
    echo "== $kind: $model, $runtime"
    xcrun simctl bootstatus "$device" -b >/dev/null
    xcrun simctl ui "$device" appearance light
    xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged --batteryLevel 100 \
        --wifiBars 3 --cellularMode active --cellularBars 4
    xcrun simctl install "$device" "$app"
    home=$(xcrun simctl get_app_container "$device" run.triib data)/Library/Application\ Support/triib-mobile
    mkdir -p "$home"
    echo '{"looks":{"appearance":"light","system_accent":false,"accent":"#757575"}}' >"$home/kept.json"
    if ! TEST_RUNNER_STORE=1 TEST_RUNNER_KIND=$kind TEST_RUNNER_SHOTS=$work \
        xcodebuild test-without-building -project "$work/ui/Touch.xcodeproj" -scheme Touch \
        -only-testing:Touch/Touch/testStorePictures \
        -destination "id=$device" -derivedDataPath "$work/touch" >"$work/$kind.log" 2>&1; then
        grep -E "^SHOWN|error:" "$work/$kind.log" | cut -c1-3000
        tail -n 20 "$work/mac.txt"
        cp "$work/$kind"-*.png "$out/"
        return 1
    fi
    xcrun simctl shutdown "$device"
    for picture in "$work/$kind"-[1-6]-*.png; do
        magick "$picture" -alpha off -strip "PNG24:$out/$(basename "$picture")"
        [ "$(magick identify -format %wx%h "$picture")" = "$size" ] || { echo "$picture isn't $size"; return 1; }
    done
    [ "$(ls "$out/$kind"-*.png | wc -l)" -eq 6 ]
}
failed=
for one in "iphone-large|iPhone (\d+) Pro Max|1320x2868" "iphone-medium|iPhone (\d+) Pro|1206x2622" \
    "ipad|iPad Pro 13-inch \(M(\d+)\)|2064x2752"; do
    IFS='|' read -r kind name size <<<"$one"
    (trap - EXIT; take "$kind" "$name" "$size") &
    wait $! || failed=1
done
[ -z "$failed" ]
