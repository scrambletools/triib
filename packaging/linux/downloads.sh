#!/usr/bin/env bash
# Puts each Linux package in DIR in one download with avb-endpointd's, gptpd's and install.sh.
set -euo pipefail
shopt -s nullglob

dir=${1:?usage: downloads.sh DIR VERSION}
version=${2:?usage: downloads.sh DIR VERSION}
here=$(cd "$(dirname "$0")" && pwd)

for path in "$dir"/triib[-_]"$version"-1[-_.]*.{deb,rpm,pkg.tar.zst}; do
    package=$(basename "$path")
    case $package in
    *.deb) system=debian arch=${package##*_} arch=${arch%.deb} end="_$arch.deb" ;;
    *.rpm) system=fedora arch=${package%.rpm} arch=${arch##*.} end=".$arch.rpm" ;;
    *) system=arch arch=${package%.pkg.tar.zst} arch=${arch##*-} end="-$arch.pkg.tar.zst" ;;
    esac
    files=("$package")
    for daemon in avb-endpointd gptpd; do
        matches=("$dir/$daemon"[-_][0-9]*"$end")
        [ ${#matches[@]} -eq 1 ] || { echo "downloads.sh: ${#matches[@]} $daemon packages end in $end" >&2; exit 1; }
        files+=("$(basename "${matches[0]}")")
    done
    name=triib-$version-$system-$arch
    tar -czf "$dir/$name.tar.gz" --owner=0 --group=0 --transform "s,^,$name/," -C "$dir" "${files[@]}" -C "$here" install.sh
    echo "$name.tar.gz: ${files[*]}"
done
