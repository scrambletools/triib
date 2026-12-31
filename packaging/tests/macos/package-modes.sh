#!/bin/bash
# Fails when a package holds a file or folder that not every user can read, which App Store Connect refuses (90255): package-modes.sh PKG
set -euo pipefail

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pkgutil --expand "$1" "$work/package"
find "$work/package" -name Bom -exec lsbom -p mf {} \; >"$work/list"
awk -F '\t' '
    { wanted = $1 ~ /^4/ ? "[57][57][57]$" : "[4-7][4-7][4-7]$" }
    $1 !~ wanted { print "not readable by everyone: " $1 " " $2; bad = 1 }
    END { print NR " files and folders checked"; exit bad || !NR }
' "$work/list"
