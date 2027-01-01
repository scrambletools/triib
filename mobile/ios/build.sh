#!/bin/bash
# build.sh iphoneos|iphonesimulator: the app, a device's unsigned.
set -euo pipefail

sdk=${1:?usage: build.sh iphoneos|iphonesimulator}
cd "$(dirname "$0")/.."
case $sdk in
    iphoneos) target=aarch64-apple-ios; platform=iPhoneOS ;;
    iphonesimulator) target=aarch64-apple-ios-sim; platform=iPhoneSimulator ;;
    *) echo "build.sh: no SDK called $sdk" >&2; exit 2 ;;
esac
export IPHONEOS_DEPLOYMENT_TARGET=17.0
cargo build --release --locked --target "$target"

out="${CARGO_TARGET_DIR:-target}"
app="$out/$sdk/triib.app"
rm -rf "$app"
mkdir -p "$app"
cp "$out/$target/release/triib-mobile" "$app/triib"
cp ios/Info.plist "$app/"
plutil -replace CFBundleSupportedPlatforms -json "[\"$platform\"]" "$app/Info.plist"
plutil -replace CFBundleVersion -string "${BUILD_NUMBER:-1}" "$app/Info.plist"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
icon="$work/Assets.xcassets/AppIcon.appiconset"
mkdir -p "$icon"
cp ios/icon-1024.png "$icon/"
cat >"$icon/Contents.json" <<END
{"images": [{"filename": "icon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
 "info": {"author": "xcode", "version": 1}}
END
xcrun actool "$work/Assets.xcassets" --compile "$app" --platform "$sdk" \
    --minimum-deployment-target "$IPHONEOS_DEPLOYMENT_TARGET" --target-device iphone --target-device ipad \
    --app-icon AppIcon --output-partial-info-plist "$work/icon.plist" >/dev/null
/usr/libexec/PlistBuddy -c "Merge $work/icon.plist" "$app/Info.plist"
plutil -lint "$app/Info.plist" >/dev/null
if [ "$sdk" = iphonesimulator ]; then
    codesign --force --sign - "$app"
fi
echo "$PWD/$app"
