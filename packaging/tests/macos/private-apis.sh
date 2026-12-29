#!/bin/bash
# Fails when an app uses system functions, frameworks or methods that Apple's SDK does not document: private-apis.sh APP
set -euo pipefail

app=$1
sdk=$(xcrun --sdk macosx --show-sdk-path)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
found=0

find "$sdk/System/Library/Frameworks" "$sdk/usr/include" "$(xcrun --find clang | xargs dirname)/../lib" \
    -name '*.h' -exec cat {} + 2>/dev/null | LC_ALL=C grep -aoE '[A-Za-z_][A-Za-z0-9_]*' | sort -u >"$work/documented"

for name in nw_path_monitor_create_for_ethernet_channel AudioHardwareCreateProcessTap AudioHardwareDestroyProcessTap; do
    grep -qx "$name" "$work/documented" || { echo "looked up while running, not in the SDK's headers: $name"; found=1; }
done

while read -r binary; do
    file "$binary" | grep -q Mach-O || continue
    echo "== ${binary#"$app"/}"
    for arch in $(lipo -archs "$binary"); do
        nm -arch "$arch" -um "$binary" | sed -nE 's/.*external (_[^ ]+) \(from ([^)]*)\).*/\1 \2/p' |
            sed -E 's/^_//; s/^OBJC_(CLASS|METACLASS)_\$_//; s/\$[A-Z0-9_$]+//' | sort -u >"$work/imports"
        [ -s "$work/imports" ] || { echo "$arch: no imports read" >&2; exit 1; }
        awk 'NR == FNR { known[$1]; next } !($1 in known)' "$work/documented" "$work/imports" >"$work/unknown"
        echo "$arch: $(wc -l <"$work/imports") imports, not in the SDK's headers: $(wc -l <"$work/unknown")"
        cat "$work/unknown"
        if grep -E '^(CGS|SLS|_?AX[A-Z].*Private)' "$work/unknown"; then found=1; fi
    done
    if otool -L "$binary" | grep PrivateFrameworks; then found=1; fi
    LC_ALL=C strings -a "$binary" >"$work/strings"
    if grep -E 'PrivateFrameworks|TimeSync\.framework|CGS(MainConnectionID|SetWindow)' "$work/strings"; then found=1; fi
    if LC_ALL=C grep -aoE '_wantsKeyDownForEvent:|busyButClickableCursor|_(help|zoom|move|wait|window)[A-Za-z]*Cursor' "$binary" | sort -u; then found=1; fi
    echo "other names like private methods, to look over:"
    LC_ALL=C grep -aoE '(^|[^A-Za-z0-9_$.])_[a-z][A-Za-z]*:([A-Za-z]+:)*' "$binary" | LC_ALL=C grep -aoE '_[a-z][A-Za-z:]*$' | sort -u || true
done < <(find "$app/Contents" -type f \( -perm -u+x -o -name '*.dylib' \))
exit $found
