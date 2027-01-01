#!/bin/bash
# Installs the App Store edition's package on this Mac and checks it: the
# sandbox and what it opens, both architectures, that it uses nothing
# macOS keeps to itself and installs nothing else, that its window opens,
# and what triib answers outside programs from in the sandbox. Signed ad
# hoc it has no entitlement for its Ethernet channel, and must say so.
# For a Mac with nothing to lose, such as a CI runner: it replaces any
# installed triib.app and its settings, and needs sudo.
#
#   packaging/tests/macos/test-app-store.sh PACKAGE
#
# TRIIB_TEST_KEEP, a folder, gets the window's picture and logs.
set -euo pipefail

package=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
here=$(cd "$(dirname "$0")" && pwd)
id=run.triib
app=/Applications/triib.app
triib="$app/Contents/MacOS/triib"
container="$HOME/Library/Containers/$id/Data"
work=$(mktemp -d)

section() { printf '\n== %s\n' "$*"; }
keep() {
    [ -n "${TRIIB_TEST_KEEP:-}" ] || return 0
    mkdir -p "$TRIIB_TEST_KEEP"
    screencapture -x "$work/screen.png" 2>/dev/null || true
    cp "$work"/*.log "$work"/*.png "$work"/*.json "$TRIIB_TEST_KEEP/" 2>/dev/null || true
    cp "$container/Library/Application Support/triib/crash.log" "$TRIIB_TEST_KEEP/" 2>/dev/null || true
    cp "$HOME"/Library/Logs/DiagnosticReports/triib* "$TRIIB_TEST_KEEP/" 2>/dev/null || true
    /usr/bin/log show --last 5m --style compact \
        --predicate 'eventMessage CONTAINS "triib" AND eventMessage CONTAINS "deny"' \
        >"$TRIIB_TEST_KEEP/denied.log" 2>&1 || true
}
fail() {
    printf 'FAIL: %s\n' "$*" >&2
    keep
    exit 1
}
quit_triib() {
    pkill -x triib || true
    for _ in $(seq 20); do
        pgrep -x triib >/dev/null || return 0
        sleep 0.5
    done
}

section "macOS $(sw_vers -productVersion), $(uname -m)"
quit_triib
sudo rm -rf "$app"
pkgutil --payload-files "$package" | grep -vE '^\.($|/triib\.app|/Applications)' &&
    fail "the package holds more than the app"
sudo installer -pkg "$package" -target /
[ -d "$app" ] || fail "$app is missing"
codesign --verify --strict --deep "$app" || fail "the app's signature does not hold"

section "The sandbox"
codesign -d --entitlements - --xml "$app" 2>/dev/null >"$work/entitlements.plist"
plutil -p "$work/entitlements.plist"
grep -q 'com.apple.security.app-sandbox' "$work/entitlements.plist" || fail "the app has no sandbox"

section "What it carries"
[ "$(ls "$app/Contents/MacOS")" = triib ] || fail "it carries more programs than triib"
[ ! -e "$app/Contents/Frameworks" ] || fail "it carries libraries"
for file in LICENSE THIRD-PARTY-LICENSES.txt; do
    [ -f "$app/Contents/Resources/licenses/$file" ] || fail "$file is missing"
done
lipo "$triib" -verify_arch arm64 x86_64 || fail "it is not for both architectures"
if otool -L "$triib" | grep -v ':$' | awk '{print $1}' | grep -vE '^(/usr/lib/|/System/Library/Frameworks/)'; then
    fail "it links what macOS does not have, or keeps to itself"
fi
nm -u "$triib" >"$work/symbols"
grep -E '^_(CGS[A-Z]|SLS|_LS)' "$work/symbols" && fail "it uses private functions"
strings -a "$triib" >"$work/strings"
grep -E 'CGSMainConnectionID|CGSSetWindowBackgroundBlurRadius|PrivateFrameworks|nw_interface_create_with_name' \
    "$work/strings" && fail "it names private functions"
[ ! -e /Library/LaunchDaemons/$id.bpf.plist ] || fail "the package installed the capture helper"
echo "nothing but triib"

section "The window"
cat >"$work/windows.swift" <<'SWIFT'
import CoreGraphics
import Foundation
let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
for window in CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? [] {
    if let owner = window[kCGWindowOwnerName as String] as? String { print(owner) }
}
SWIFT
xcrun swiftc -O -o "$work/windows" "$work/windows.swift"
wait_for_window() {
    for _ in $(seq 60); do
        "$work/windows" | grep -qx triib && return 0
        sleep 0.5
    done
    return 1
}
open --stderr "$work/first.log" "$app"
wait_for_window || fail "triib's window did not open"
sleep 3
pgrep -x triib >/dev/null || fail "triib quit after opening its window"
[ -d "$container" ] || fail "macOS made no container, so triib is not in the sandbox"
quit_triib

section "Answers from the sandbox"
interface=$(route -n get default | awk '/interface:/{print $2}')
settings="$container/Library/Application Support/triib"
mkdir -p "$settings"
cat >"$settings/triib.toml" <<TOML
outside_control = true
allowed_agents = ["triib-test"]
interface = "$interface"
allow_phones = true
TOML
# triib --mcp starts triib itself.
python3 "$here/mcp.py" "$triib" triib-test status | tee "$work/status.json" ||
    fail "triib --mcp did not reach triib"
sleep 6
python3 "$here/mcp.py" "$triib" triib-test status | tee "$work/status.json" ||
    fail "triib --mcp did not reach triib"
wait_for_window || fail "triib's window did not open again"
grep -q "\"name\": \"$interface\"" "$work/status.json" || fail "triib does not see $interface"
if grep -q custom-protocol "$work/entitlements.plist"; then
    grep -q '"network": "running"' "$work/status.json" || fail "its network does not run"
else
    grep -q 'networking.custom-protocol' "$work/status.json" ||
        fail "it does not say the entitlement is missing"
fi
section "Phones"
plutil -extract NSBonjourServices json -o - "$app/Contents/Info.plist" | grep -q _triib._tcp ||
    fail "it does not say that it announces itself"
lsof -nP -a -c triib -iTCP -sTCP:LISTEN | tee "$work/phones.log"
port=$(awk '$1 == "triib" {sub(/.*:/, "", $9); print $9; exit}' "$work/phones.log")
[ -n "$port" ] || fail "it does not listen for phones"
openssl s_client -connect "127.0.0.1:$port" </dev/null >"$work/tls.log" 2>&1 || true
grep -q 'BEGIN CERTIFICATE' "$work/tls.log" || fail "it does not answer phones over TLS"
grep -E '^ *(Protocol|Cipher) *:|^New' "$work/tls.log" || true
keep
quit_triib
# Opened as an app it needs the user's Allow to reach the local network, which a program started from a shell has.
"$triib" 2>"$work/second.log" &
wait_for_window || fail "triib's window did not open from a shell"
# dns-sd holds back what it says unless it writes to a terminal.
python3 - >"$work/announced.log" <<'PYTHON'
import os, pty, select, subprocess, time
ours, its = pty.openpty()
browsing = subprocess.Popen(["dns-sd", "-B", "_triib._tcp", "local"], stdout=its, stderr=its)
said, until = b"", time.monotonic() + 20
while time.monotonic() < until and b" Add " not in said:
    if select.select([ours], [], [], 1)[0]:
        said += os.read(ours, 4096)
browsing.kill()
print(said.decode(errors="replace"))
PYTHON
cat "$work/announced.log"
if ! grep -q ' Add .*_triib\._tcp\.' "$work/announced.log"; then
    /usr/bin/log show --last 3m --style compact \
        --predicate 'eventMessage CONTAINS[c] "triib" AND (process == "mDNSResponder" OR process == "nehelper" OR process == "kernel" OR process == "sandboxd")' |
        tail -40
    fail "it does not announce itself on the network"
fi
keep
quit_triib

section "Passed: $(basename "$package")"
