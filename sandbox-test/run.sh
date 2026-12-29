#!/bin/bash
# Compares what a program reaches with and without the App Sandbox.
cd "$(dirname "$0")"
sw_vers; uname -m
sdk=$(xcrun --show-sdk-path)/System/Library/Frameworks/AudioVideoBridging.framework/Headers
echo "== framework calls that take any entity"
grep -hnE '^[-+@].*(send|discover|Remote|initWithInterface|setResponseHandler|class|API_)' "$sdk"/AVB{Interface,EthernetInterface,17221EntityDiscovery,17221AECPInterface,17221ACMPInterface}.h
grep -hniE 'sandbox|entitle' "$sdk"/*.h
clang -fobjc-arc -framework Foundation -framework AudioVideoBridging probe.m -o probe || exit 1
sudo chmod 666 /dev/bpf*; ls -l /dev/bpf* | head -3
app() { # name, extra entitlements
  mkdir -p "$1.app/Contents/MacOS"; cp probe "$1.app/Contents/MacOS/$1"
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>run.triib.test.%s</string><key>CFBundleExecutable</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>' "$1" "$1" >"$1.app/Contents/Info.plist"
  printf '<?xml version="1.0"?><plist version="1.0"><dict>%s</dict></plist>' "$2" >"$1.entitlements"
  codesign -f -s - --entitlements "$1.entitlements" "$1.app"
  echo "== $1"; "$1.app/Contents/MacOS/$1"; echo "exit $?"
}
box='<key>com.apple.security.app-sandbox</key><true/><key>com.apple.security.network.client</key><true/><key>com.apple.security.network.server</key><true/>'
app plain ''
app sandboxed "$box"
app excepted "$box<key>com.apple.security.temporary-exception.files.absolute-path.read-write</key><array><string>/dev/</string></array>"
sleep 3
echo "== what the sandbox denied"
sudo log show --last 3m --style compact --predicate 'eventMessage CONTAINS "deny("' | grep -E 'sandboxed|excepted' | sort -u -k6 | head -40
true
