#!/bin/bash
# sign.sh APP OUT: a package signed with PROFILE and IDENTITY, for internal testers only unless TRIAL=false; uploads nothing.
set -euo pipefail

app=${1:?usage: sign.sh APP OUT}
out=${2:?usage: sign.sh APP OUT}
: "${PROFILE:?the provisioning profile}" "${IDENTITY:?the Apple Distribution identity}"
team=$(sed -n 's/.*(\([A-Z0-9]*\))$/\1/p' <<<"$IDENTITY")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
archive="$work/triib.xcarchive"
mkdir -p "$archive/Products/Applications" "$out"
ditto "$app" "$archive/Products/Applications/triib.app"
app="$archive/Products/Applications/triib.app"
of() { plutil -extract "$1" raw "$app/Info.plist"; }
bundle=$(of CFBundleIdentifier)
if [ "${TRIAL:-true}" = true ]; then
    plutil -replace ITSAppUsesNonExemptEncryption -bool false "$app/Info.plist"
fi

security cms -D -i "$PROFILE" >"$work/profile.plist"
allowed=$(plutil -extract Entitlements.application-identifier raw "$work/profile.plist")
if [ "$allowed" != "$team.$bundle" ]; then
    echo "::error::the profile is for $allowed, not $team.$bundle" >&2
    exit 1
fi
uuid=$(plutil -extract UUID raw "$work/profile.plist")
for folder in "$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles" "$HOME/Library/MobileDevice/Provisioning Profiles"; do
    mkdir -p "$folder"
    cp "$PROFILE" "$folder/$uuid.mobileprovision"
done

plist() {
    plutil -create xml1 "$1"
    while read -r key type value; do
        plutil -insert "$key" "-$type" "$value" "$1"
    done
}
plist "$work/entitlements.plist" <<END
application-identifier string $team.$bundle
com\.apple\.developer\.team-identifier string $team
END
codesign --force --sign - --entitlements "$work/entitlements.plist" "$app"
plist "$archive/Info.plist" <<END
ArchiveVersion integer 2
CreationDate date $(date -u +%Y-%m-%dT%H:%M:%SZ)
Name string triib
SchemeName string triib
ApplicationProperties json {"ApplicationPath":"Applications/triib.app","Architectures":["arm64"],"CFBundleIdentifier":"$bundle","CFBundleShortVersionString":"$(of CFBundleShortVersionString)","CFBundleVersion":"$(of CFBundleVersion)","SigningIdentity":"","Team":"$team"}
END
plist "$work/options.plist" <<END
method string app-store-connect
destination string export
signingStyle string manual
signingCertificate string Apple Distribution
provisioningProfiles json {"$bundle":"$uuid"}
teamID string $team
testFlightInternalTestingOnly bool ${TRIAL:-true}
manageAppVersionAndBuildNumber bool false
uploadSymbols bool false
END
xcodebuild -exportArchive -archivePath "$archive" -exportPath "$work/export" -exportOptionsPlist "$work/options.plist"

unzip -q "$work"/export/*.ipa -d "$work/inside"
signed="$work/inside/Payload/triib.app"
codesign --verify --strict --deep --verbose=2 "$signed"
codesign -dvv "$signed" 2>&1 | grep -Fx "Authority=$IDENTITY"
codesign -d --entitlements - "$signed"
[ -f "$signed/embedded.mobileprovision" ]
if [ "${TRIAL:-true}" = true ]; then
    [ "$(plutil -extract TFInternalTestingOnly raw "$signed/Info.plist")" = true ]
fi
cp "$work"/export/*.ipa "$out/triib-$(of CFBundleVersion).ipa"
