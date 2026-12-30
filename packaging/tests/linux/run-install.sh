#!/usr/bin/env bash
# Installs DOWNLOAD, an archive from downloads.sh, in a fresh container of IMAGE as the website says, over OTHER packages, if any:
#   packaging/tests/linux/run-install.sh IMAGE DOWNLOAD [OTHER...]
set -euo pipefail

image=${1:?usage: run-install.sh IMAGE DOWNLOAD [OTHER...]}
download=$(readlink -f "${2:?usage: run-install.sh IMAGE DOWNLOAD [OTHER...]}")
root=$(cd "$(dirname "$0")/../../.." && pwd)
case $download in
*-amd64.tar.gz | *-x86_64.tar.gz) platform=amd64 ;;
*-arm64.tar.gz | *-aarch64.tar.gz) platform=arm64 ;;
*) platform=riscv64 ;;
esac
options=(--rm --platform "linux/$platform" -v "$download:/download/$(basename "$download"):ro"
    -v "$root/packaging/tests/linux:/tests:ro")
others=()
for file in "${@:3}"; do
    options+=(-v "$(readlink -f "$file"):/others/$(basename "$file"):ro")
    others+=("/others/$(basename "$file")")
done
docker run "${options[@]}" "$image" /tests/test-install.sh "${others[@]}"
