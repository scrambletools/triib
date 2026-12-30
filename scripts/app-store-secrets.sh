#!/bin/bash
# Saves the App Store's signing files as GitHub secrets: app-store-secrets.sh FOLDER API_KEY.p8 [--replace], see docs/RELEASING.md.
set -euo pipefail
umask 077

folder=${1:?the folder with the keys, certificates and profile}
api_key=${2:?the App Store Connect API key, AuthKey_ID.p8}
replace=${3:-}
org=${ORG:-scrambletools}
app=${APP:-triib}
bundle=${BUNDLE:-run.triib}
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail() { echo "$*" >&2; exit 1; }

for file in app.key installer.key app.cer installer.cer "$app.provisionprofile"; do
    [ -s "$folder/$file" ] || fail "$folder/$file is missing"
done
key_id=$(basename "$api_key" .p8 | sed -n 's/^AuthKey_\([A-Z0-9]*\).*/\1/p')
[ -s "$api_key" ] && [ -n "$key_id" ] || fail "$api_key is not an AuthKey_ID.p8 file"
issuer=$(gh variable get APPLE_API_ISSUER -R "$org/$app")

saved=$(gh secret list --org "$org" --json name --jq '.[].name'; gh secret list -R "$org/$app" --json name --jq '.[].name')
names=(APP_STORE_APP_P12 APP_STORE_INSTALLER_P12 APP_STORE_P12_PASSWORD APP_STORE_API_KEY APP_STORE_PROFILE)
for name in "${names[@]}"; do
    if grep -qx "$name" <<<"$saved" && [ "$replace" != --replace ]; then
        fail "$name is saved already: add --replace to change it"
    fi
done

openssl rand -hex 24 | tr -d '\n' >"$work/password"
bundle_certificate() {
    local name=$1 expected=$2 url
    openssl x509 -inform DER -in "$folder/$name.cer" -out "$work/$name.pem"
    [ "$(openssl x509 -in "$work/$name.pem" -pubkey -noout)" = "$(openssl pkey -in "$folder/$name.key" -pubout)" ] ||
        fail "$name.cer is not for $name.key"
    openssl x509 -in "$work/$name.pem" -noout -checkend 86400 >/dev/null || fail "$name.cer has expired"
    identity=$(openssl x509 -in "$work/$name.pem" -noout -subject -nameopt multiline | sed -n 's/^ *commonName *= //p')
    case "$identity" in "$expected: "*) ;; *) fail "$name.cer is for $identity, not $expected" ;; esac
    url=$(openssl x509 -in "$work/$name.pem" -noout -ext authorityInfoAccess | sed -n 's/.*CA Issuers - URI:\(http.*\)/\1/p' | head -1)
    curl -fsS "$url" -o "$work/$name-issuer.der"
    openssl x509 -inform DER -in "$work/$name-issuer.der" -out "$work/$name-issuer.pem"
    openssl verify -ignore_critical -partial_chain -trusted "$work/$name-issuer.pem" "$work/$name.pem" >/dev/null || fail "$name.cer is not from its issuer"
    openssl pkcs12 -export -inkey "$folder/$name.key" -in "$work/$name.pem" -certfile "$work/$name-issuer.pem" -name "$identity" \
        -keypbe PBE-SHA1-3DES -certpbe PBE-SHA1-3DES -macalg sha1 -passout "file:$work/password" -out "$work/$name.p12"
}
bundle_certificate app "Apple Distribution"
app_identity=$identity
bundle_certificate installer "3rd Party Mac Developer Installer"
installer_identity=$identity

openssl smime -verify -noverify -inform DER -in "$folder/$app.provisionprofile" -out "$work/profile.plist" 2>/dev/null
python3 - "$work/profile.plist" "$bundle" "$folder/app.cer" <<'PY'
import datetime, plistlib, sys
with open(sys.argv[1], "rb") as file:
    profile = plistlib.load(file)
with open(sys.argv[3], "rb") as file:
    certificate = file.read()
entitlements = profile["Entitlements"]
identifier = entitlements["com.apple.application-identifier"].split(".", 1)[1]
if identifier != sys.argv[2]:
    sys.exit(f"The profile is for {identifier}, not {sys.argv[2]}")
if "ProvisionedDevices" in profile or profile.get("ProvisionsAllDevices"):
    sys.exit("The profile is not for the App Store")
if certificate not in profile["DeveloperCertificates"]:
    sys.exit("The profile does not have the certificate app.cer")
if profile["ExpirationDate"] < datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None):
    sys.exit("The profile has expired")
for name in ("custom-protocol", "topology-observation"):
    if not entitlements.get(f"com.apple.developer.networking.{name}"):
        sys.exit(f"The profile lacks com.apple.developer.networking.{name}")
PY
ASC_KEY_FILE=$api_key ASC_KEY_ID=$key_id ASC_ISSUER=$issuer "$here/app-store-prepare.py" check

shared=(--org "$org" --visibility selected --repos "$app")
encode() { openssl base64 -A -in "$1"; }
encode "$work/app.p12" | gh secret set APP_STORE_APP_P12 "${shared[@]}"
encode "$work/installer.p12" | gh secret set APP_STORE_INSTALLER_P12 "${shared[@]}"
gh secret set APP_STORE_P12_PASSWORD "${shared[@]}" <"$work/password"
encode "$api_key" | gh secret set APP_STORE_API_KEY "${shared[@]}"
encode "$folder/$app.provisionprofile" | gh secret set APP_STORE_PROFILE -R "$org/$app"
gh variable set APP_STORE_APP_IDENTITY "${shared[@]}" --body "$app_identity"
gh variable set APP_STORE_INSTALLER_IDENTITY "${shared[@]}" --body "$installer_identity"
gh variable set APP_STORE_API_KEY_ID "${shared[@]}" --body "$key_id"
echo "Saved for $app. App Store updates stay off until its variable MAC_APP_STORE is true."
