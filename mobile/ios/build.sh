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
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [ "$sdk" = iphonesimulator ]; then
    # The simulator's keychain reads the entitlements from the program itself.
    plutil -create xml1 "$work/entitlements"
    plutil -insert application-identifier -string SIMULATOR.run.triib "$work/entitlements"
    xcrun derq query -f xml -i "$work/entitlements" -o "$work/entitlements.der" --raw
    export CARGO_TARGET_AARCH64_APPLE_IOS_SIM_RUSTFLAGS="
        -Clink-arg=-Wl,-sectcreate,__TEXT,__entitlements,$work/entitlements
        -Clink-arg=-Wl,-sectcreate,__TEXT,__ents_der,$work/entitlements.der"
fi
cargo build --release --locked --target "$target"

out="${CARGO_TARGET_DIR:-target}"
app="$out/$sdk/triib.app"
rm -rf "$app"
mkdir -p "$app"
cp "$out/$target/release/triib-mobile" "$app/triib"
cp ios/Info.plist ios/PrivacyInfo.xcprivacy "$app/"
plutil -replace CFBundleSupportedPlatforms -json "[\"$platform\"]" "$app/Info.plist"
release=$(sed -n 's/^version = "\(.*\)"/\1/p' ../Cargo.toml | head -1)
plutil -replace CFBundleShortVersionString -string "$release" "$app/Info.plist"
plutil -replace CFBundleVersion -string "${BUILD_NUMBER:-1}" "$app/Info.plist"
version=$(xcrun --sdk "$sdk" --show-sdk-version)
build=$(xcrun --sdk "$sdk" --show-sdk-build-version)
read -r xcode xcode_build < <(xcodebuild -version | awk '
    /^Xcode/ { split($2, v, "."); printf "%02d%d%d ", v[1], v[2], v[3] }
    /^Build/ { print $3 }')
while read -r key value; do
    plutil -replace "$key" -string "$value" "$app/Info.plist"
done <<END
DTPlatformName $sdk
DTPlatformVersion $version
DTPlatformBuild $build
DTSDKName $sdk$version
DTSDKBuild $build
DTXcode $xcode
DTXcodeBuild $xcode_build
DTCompiler com.apple.compilers.llvm.clang.1_0
END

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
