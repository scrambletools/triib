#!/bin/bash
# Builds triib.app on macOS, with triib-cli beside the app's own binary,
# and with --pkg an installer package that also sets up capture access.
# The app is signed ad hoc, which Apple Silicon needs to run it at all,
# unless an identity is given, as below. A release carries Scramble
# Tools' Developer ID signatures and is notarized (docs/RELEASING.md).
#
#   packaging/macos/bundle.sh [--pkg] [--out DIR] [--arch arm64|x86_64]
#   packaging/macos/bundle.sh --app-store [--pkg] [--out DIR]
#
# The app is built for this Mac's architecture unless --arch names the
# other: arm64 for Apple Silicon, x86_64 for Intel. The package installs
# only on a Mac of that architecture, and its name ends in it.
#
# triib reaches the network through the BPF devices, which are root's
# alone at every start. The package installs a launch daemon that opens
# them to the access_bpf group at each start, as Wireshark's ChmodBPF
# does with the same group, and adds the user installing it to the group.
# The installer's first page says so and why (welcome.html), and as it
# opens, it warns when the Mac has no AVB Ethernet port
# (distribution.xml).
#
# --app-store builds the edition for the Mac App Store instead, for both
# architectures in one app: in Apple's sandbox, as app-store.entitlements
# opens it, on an Ethernet channel rather than the BPF devices, without
# triib-cli and the video preview. TRIIB_PROFILE, its provisioning
# profile, goes into the app, which then names the team as the profile
# does and asks for the entitlements of the channel and of the interfaces'
# addresses; macOS ends an app that asks for them without a profile, so
# one signed ad hoc runs but reaches no network. TRIIB_BUILD numbers the build, which the App Store wants higher
# for each upload of a version; the version by default. Its package, from
# --pkg, holds only the app.
#
# TRIIB_PRODUCTION=1 makes a release build, as in CI; without it the app
# is the development build, with its own settings and cache.
#
# FFMPEG_DIR, an FFmpeg that scripts/ffmpeg-build.sh built for the same
# architecture, gives the app the video preview, with FFmpeg's libraries
# and licenses inside it.
#
# TRIIB_SIGN_IDENTITY signs with that identity rather than ad hoc, from
# the keychain TRIIB_SIGN_KEYCHAIN when given, unlocked with
# TRIIB_SIGN_KEYCHAIN_PASSWORD. An ad hoc signature changes with every
# build, so macOS asks again for the microphone and audio recording; one
# that stays, such as a local certificate's, keeps what was allowed.
# TRIIB_INSTALLER_IDENTITY signs the package, from the same keychain.
# TRIIB_NOTARY_KEY, an App Store Connect API key's .p8 file, with
# TRIIB_NOTARY_KEY_ID and TRIIB_NOTARY_ISSUER, has the package notarized
# and the ticket stapled to it.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
here="$root/packaging/macos"
out="$root/target/macos"
pkg=false
store=false
arch=$(uname -m)
while [ $# -gt 0 ]; do
    case "$1" in
        --pkg) pkg=true ;;
        --app-store) store=true ;;
        --out) out=$2; shift ;;
        --arch) arch=$2; shift ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done
case "$arch" in
    arm64) triple=aarch64-apple-darwin ;;
    x86_64) triple=x86_64-apple-darwin ;;
    *) echo "unknown architecture: $arch (arm64 or x86_64)" >&2; exit 2 ;;
esac

version=$(sed -n 's/^version = "\(.*\)"/\1/p' "$root/Cargo.toml" | head -1)
if [ -n "${TRIIB_PRODUCTION:-}" ]; then
    name=triib; id=run.triib
else
    name=triib-dev; id=run.triib.dev
fi

if $store; then
    # Apart from other builds, whose features differ.
    built="$root/target/app-store"
    slices=()
    for triple in aarch64-apple-darwin x86_64-apple-darwin; do
        cargo build --release --locked -p triib --features triib/app-store --target "$triple" \
            --manifest-path "$root/Cargo.toml" --target-dir "$built"
        slices+=("$built/$triple/release/triib")
    done
    lipo -create "${slices[@]}" -output "$built/triib"
    programs=("$built/triib")
else
    # Built for the other architecture, the programs go under its own target
    # folder, so this Mac's build stays where it was.
    build=(cargo build --release --locked -p triib -p triib-cli --manifest-path "$root/Cargo.toml")
    if [ -n "${FFMPEG_DIR:-}" ]; then
        build+=(--features triib/video-preview)
    fi
    if [ "$arch" = "$(uname -m)" ]; then
        "${build[@]}"
        built="$root/target/release"
    else
        "${build[@]}" --target "$triple"
        built="$root/target/$triple/release"
    fi
    programs=("$built/triib" "$built/triib-cli")
fi

app="$out/$name.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources/licenses/fonts"
cp "${programs[@]}" "$app/Contents/MacOS/"
cp "$root/LICENSE" "$root/packaging/third-party/THIRD-PARTY-LICENSES.txt" "$app/Contents/Resources/licenses/"
cp "$root"/packaging/licenses/* "$app/Contents/Resources/licenses/fonts/"

# FFmpeg's libraries in Frameworks, each named as triib was linked
# against it and found there through the app's rpath.
frameworks="$app/Contents/Frameworks"
if [ -n "${FFMPEG_DIR:-}" ] && ! $store; then
    mkdir -p "$frameworks" "$app/Contents/Resources/licenses/ffmpeg"
    cp "$FFMPEG_DIR"/share/licenses/ffmpeg/* "$app/Contents/Resources/licenses/ffmpeg/"
    carried=""
    for library in avcodec avdevice avfilter avformat avutil swresample swscale; do
        linked=$(otool -D "$FFMPEG_DIR/lib/lib$library.dylib" | sed -n 2p)
        cp "$FFMPEG_DIR/lib/${linked##*/}" "$frameworks/"
        carried="$carried ${linked##*/} "
    done
    for file in "$app/Contents/MacOS/triib" "$frameworks"/*.dylib; do
        chmod u+w "$file"
        case "$file" in *.dylib) install_name_tool -id "@rpath/${file##*/}" "$file" ;; esac
        otool -L "$file" | awk 'NR > 1 { print $1 }' | while read -r linked; do
            case "$carried" in
                *" ${linked##*/} "*) install_name_tool -change "$linked" "@rpath/${linked##*/}" "$file" ;;
            esac
        done
    done
    install_name_tool -add_rpath @executable_path/../Frameworks "$app/Contents/MacOS/triib"
fi

# The icon, when there is one: each size an .iconset asks for, from the
# PNGs the Linux packages use and the 1024 one they are made from.
icons="$root/data/icons/hicolor"
png() { echo "$icons/$1x$1/apps/run.triib.png"; }
icon_entry=""
if [ -e "$(png 512)" ]; then
    iconset=$(mktemp -d)/triib.iconset
    mkdir -p "$iconset"
    for size in 16 32 128 256 512; do
        cp "$(png $size)" "$iconset/icon_${size}x${size}.png"
    done
    cp "$(png 32)" "$iconset/icon_16x16@2x.png"
    cp "$(png 64)" "$iconset/icon_32x32@2x.png"
    cp "$(png 256)" "$iconset/icon_128x128@2x.png"
    cp "$(png 512)" "$iconset/icon_256x256@2x.png"
    cp "$root/data/icons/triib-1024.png" "$iconset/icon_512x512@2x.png"
    iconutil -c icns "$iconset" -o "$app/Contents/Resources/triib.icns"
    icon_entry="<key>CFBundleIconFile</key><string>triib</string>"
fi

build=$version
copyright="Copyright © 2026 Scramble Tools LLC, GPL-3.0-or-later"
usage='<key>NSAudioCaptureUsageDescription</key><string>triib plays what apps send to an audio device, such as this Mac'"'"'s own AVB streams, through an output you pick, when you ask it to listen.</string>
    <key>NSMicrophoneUsageDescription</key><string>triib plays an audio input, such as this Mac'"'"'s own AVB streams, through an output you pick, when you ask it to listen.</string>'
network='<key>NSLocalNetworkUsageDescription</key><string>triib finds the AVB devices on your network, and shows and changes how they are connected. Phones and tablets you allow reach it there too.</string>
    <key>NSBonjourServices</key><array><string>_triib._tcp</string></array>'
if $store; then
    build=${TRIIB_BUILD:-$version}
    copyright="Copyright © 2026 Scramble Tools LLC"
    # Its only encryption is macOS's own.
    usage='<key>ITSAppUsesNonExemptEncryption</key><false/>'
fi
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>$name</string>
    <key>CFBundleDisplayName</key><string>$name</string>
    <key>CFBundleIdentifier</key><string>$id</string>
    <key>CFBundleExecutable</key><string>triib</string>
    $icon_entry
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$version</string>
    <key>CFBundleVersion</key><string>$build</string>
    <key>LSMinimumSystemVersion</key><string>11.0</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.music</string>
    <key>NSHighResolutionCapable</key><true/>
    $usage
    $network
    <key>NSHumanReadableCopyright</key><string>$copyright</string>
</dict>
</plist>
PLIST
if $store; then
    # What Xcode writes about how an app was built, which the App Store
    # reads.
    sdk=$(xcrun --sdk macosx --show-sdk-version)
    xcode=$(xcodebuild -version | awk 'NR == 1 {split($2, v, "."); printf "%02d%d%d", v[1], v[2], v[3]}')
    for entry in "BuildMachineOSBuild=$(sw_vers -buildVersion)" DTPlatformName=macosx \
        "DTPlatformVersion=$sdk" "DTSDKName=macosx$sdk" \
        "DTSDKBuild=$(xcrun --sdk macosx --show-sdk-build-version)" "DTXcode=$xcode" \
        "DTXcodeBuild=$(xcodebuild -version | awk 'NR == 2 {print $3}')"; do
        plutil -insert "${entry%%=*}" -string "${entry#*=}" "$app/Contents/Info.plist"
    done
    plutil -insert CFBundleSupportedPlatforms -json '["MacOSX"]' "$app/Contents/Info.plist"
    # Apple then offers the build to internal testers in TestFlight alone.
    if [ -n "${TRIIB_TRIAL:-}" ]; then
        plutil -insert TFInternalTestingOnly -bool true "$app/Contents/Info.plist"
    fi
    if [ -n "${TRIIB_PROFILE:-}" ]; then
        cp "$TRIIB_PROFILE" "$app/Contents/embedded.provisionprofile"
    fi
fi
plutil -lint "$app/Contents/Info.plist" >/dev/null

chmod -R a+rX "$app"
# Extended attributes would go into the package as AppleDouble files.
xattr -cr "$app"
# The hardened runtime, which notarization asks for, every build alike;
# under it the microphone takes the entitlement, which only the app needs.
sign=(--force --options runtime --sign "${TRIIB_SIGN_IDENTITY:--}")
if [ -n "${TRIIB_SIGN_KEYCHAIN:-}" ]; then
    security unlock-keychain -p "${TRIIB_SIGN_KEYCHAIN_PASSWORD:-}" "$TRIIB_SIGN_KEYCHAIN"
    sign+=(--keychain "$TRIIB_SIGN_KEYCHAIN")
fi
# Notarization also asks for a secure timestamp, which any identity gets,
# named or given by its SHA-1 hash.
if [ -n "${TRIIB_SIGN_IDENTITY:-}" ] && [ "$TRIIB_SIGN_IDENTITY" != - ]; then
    sign+=(--timestamp)
fi
if [ -d "$frameworks" ]; then
    for library in "$frameworks"/*.dylib; do
        codesign "${sign[@]}" "$library"
    done
fi
if ! $store; then
    codesign "${sign[@]}" --identifier "$id.cli" "$app/Contents/MacOS/triib-cli"
fi
# Signed without a team, ad hoc or locally, triib would refuse FFmpeg's libraries.
entitlements="$here/triib.entitlements"
team=""
if [ -d "$frameworks" ]; then
    team=$(codesign -dv "$frameworks"/libavcodec.*.dylib 2>&1 | sed -n 's/^TeamIdentifier=//p')
fi
if [ "$team" = "not set" ]; then
    entitlements=$(mktemp -d)/triib.entitlements
    cp "$here/triib.entitlements" "$entitlements"
    /usr/libexec/PlistBuddy -c "Add :com.apple.security.cs.disable-library-validation bool true" "$entitlements"
fi
if $store; then
    entitlements=$(mktemp -d)/triib.entitlements
    cp "$here/app-store.entitlements" "$entitlements"
    if [ -n "${TRIIB_PROFILE:-}" ]; then
        # The App Store asks for the team and the app's id as the profile
        # has them.
        profile=$(mktemp)
        security cms -D -i "$TRIIB_PROFILE" >"$profile"
        team=$(plutil -extract TeamIdentifier.0 raw "$profile")
        buddy() { /usr/libexec/PlistBuddy -c "$1" "$entitlements"; }
        buddy "Add :com.apple.application-identifier string $team.$id"
        buddy "Add :com.apple.developer.team-identifier string $team"
        buddy "Add :com.apple.developer.networking.custom-protocol bool true"
        # Without it macOS 27 hides the addresses of the Mac's interfaces.
        buddy "Add :com.apple.developer.networking.topology-observation bool true"
    fi
fi
codesign "${sign[@]}" --entitlements "$entitlements" "$app"
codesign --verify --strict "$app"
echo "$app"

if $pkg && $store; then
    package="$out/$name-$version-app-store.pkg"
    rm -f "$package"
    product=(--component "$app" /Applications)
    if [ -n "${TRIIB_INSTALLER_IDENTITY:-}" ]; then
        product+=(--sign "$TRIIB_INSTALLER_IDENTITY")
        if [ -n "${TRIIB_SIGN_KEYCHAIN:-}" ]; then
            product+=(--keychain "$TRIIB_SIGN_KEYCHAIN")
        fi
    fi
    productbuild "${product[@]}" "$package" >/dev/null
    echo "$package"
elif $pkg; then
    payload=$(mktemp -d)
    mkdir -p "$payload/Applications" "$payload/Library/LaunchDaemons" \
        "$payload/Library/Application Support/triib"
    cp -R "$app" "$payload/Applications/"
    cp "$here/run.triib.bpf.plist" "$payload/Library/LaunchDaemons/"
    install -m 755 "$here/bpf-access" "$here/uninstall" "$payload/Library/Application Support/triib/"
    scripts=$(mktemp -d)
    install -m 755 "$here/postinstall" "$scripts/postinstall"
    # The app goes to /Applications even when a copy is elsewhere, and
    # replaces the one there whatever its bundle ID, as releases up to
    # 1.1.1 had another.
    components=$(mktemp -d)/components.plist
    pkgbuild --analyze --root "$payload" "$components" >/dev/null
    plutil -replace 0.BundleIsRelocatable -bool false "$components"
    plutil -replace 0.BundleHasStrictIdentifier -bool false "$components"
    component=$(mktemp -d)
    pkgbuild --root "$payload" --component-plist "$components" --scripts "$scripts" \
        --identifier "$id" --version "$version" --install-location / "$component/$id.pkg" >/dev/null
    distribution=$(mktemp -d)/distribution.xml
    sed -e "s/@NAME@/$name/g" -e "s/@ID@/$id/g" -e "s/@VERSION@/$version/g" \
        -e "s/@ARCH@/$arch/g" -e "s/@PACKAGE@/$id.pkg/g" \
        "$here/distribution.xml" >"$distribution"
    package="$out/$name-$version-$arch.pkg"
    rm -f "$package"
    resources=$(mktemp -d)
    cp "$here/welcome.html" "$resources/"
    product=(--distribution "$distribution" --package-path "$component" --resources "$resources")
    if [ -n "${TRIIB_INSTALLER_IDENTITY:-}" ]; then
        product+=(--sign "$TRIIB_INSTALLER_IDENTITY" --timestamp)
        if [ -n "${TRIIB_SIGN_KEYCHAIN:-}" ]; then
            product+=(--keychain "$TRIIB_SIGN_KEYCHAIN")
        fi
    fi
    productbuild "${product[@]}" "$package" >/dev/null
    if [ -n "${TRIIB_NOTARY_KEY:-}" ]; then
        notary=(--key "$TRIIB_NOTARY_KEY" --key-id "${TRIIB_NOTARY_KEY_ID:?}"
            --issuer "${TRIIB_NOTARY_ISSUER:?}")
        result=$(xcrun notarytool submit "$package" "${notary[@]}" --wait --output-format json) || true
        status=$(plutil -extract status raw -o - - <<<"$result" 2>/dev/null || echo none)
        if [ "$status" != Accepted ]; then
            echo "notarization: $status" >&2
            echo "$result" >&2
            submission=$(plutil -extract id raw -o - - <<<"$result" 2>/dev/null || true)
            if [ -n "$submission" ]; then
                xcrun notarytool log "$submission" "${notary[@]}" >&2 || true
            fi
            exit 1
        fi
        # The ticket can take a moment to reach Apple's servers after the
        # package is accepted, so stapling is tried again before failing.
        for attempt in 1 2 3 4 5; do
            if staple=$(xcrun stapler staple "$package" 2>&1); then
                break
            fi
            if [ "$attempt" = 5 ]; then
                echo "$staple" >&2
                exit 1
            fi
            sleep 30
        done
    fi
    echo "$package"
fi
