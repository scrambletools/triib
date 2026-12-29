#!/bin/bash
# Whether an Ethernet channel opens with and without the App Sandbox.
cd "$(dirname "$0")"
sw_vers; uname -m; csrutil status; sysctl -n kern.bootargs
i=$(route -n get default | awk '/interface:/{print $2}')
clang -fobjc-arc -framework Foundation -framework Network channel.m -o probe || exit 1
app() {
  mkdir -p "$1.app/Contents/MacOS"; cp probe "$1.app/Contents/MacOS/$1"
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>run.triib.test.%s</string><key>CFBundleExecutable</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' "$1" "$1" >"$1.app/Contents/Info.plist"
  printf '<?xml version="1.0"?><plist version="1.0"><dict>%s</dict></plist>' "$2" >"$1.entitlements"
  codesign -f -s - --entitlements "$1.entitlements" "$1.app" 2>/dev/null
  echo "== $1"; "$1.app/Contents/MacOS/$1" "$i"; echo "exit $?"
}
box='<key>com.apple.security.app-sandbox</key><true/><key>com.apple.security.network.client</key><true/><key>com.apple.security.network.server</key><true/>'
own='<key>com.apple.developer.networking.custom-protocol</key><true/>'
app plain ''
app entitled "$own"
app sandboxed "$box"
app boxentitled "$box$own"
echo "== log"
sudo log show --last 1m --style compact --predicate 'eventMessage CONTAINS "entitled" OR eventMessage CONTAINS "custom-protocol" OR (eventMessage CONTAINS "deny(" AND eventMessage CONTAINS "sandboxed")' | grep -vE 'siriknow|mdworker|log run' | cut -c1-260 | tail -25
true
