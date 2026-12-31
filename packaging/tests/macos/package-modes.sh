#!/bin/bash
# Fails when a package holds a file or folder that not every user can read, which App Store Connect refuses (90255): package-modes.sh PKG
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pkgutil --expand "$1" "$work/package"
find "$work/package" -name Bom -exec lsbom -p mf {} \; >"$work/list"
# productbuild lists the package's own root once with no mode.
awk -F '\t' '
    $1 == "0" && $2 == "." { next }
    { wanted = $1 ~ /^4/ ? "[57][57][57]$" : "[4-7][4-7][4-7]$" }
    $1 !~ wanted { print "not readable by everyone: " $1 " " $2; bad = 1 }
    { checked++ }
    END { print checked + 0 " files and folders checked"; exit bad || !checked }
' "$work/list"
