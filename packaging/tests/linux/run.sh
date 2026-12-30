#!/usr/bin/env bash
# Runs test-package.sh in a fresh container of IMAGE, with Docker, under
# QEMU when the package's architecture is not the host's:
#
#   packaging/tests/linux/run.sh IMAGE PACKAGE [PREVIOUS [OWN...]]
#   packaging/tests/linux/run.sh debian:13 dist/triib_1.8.0-1_amd64.deb
#   packaging/tests/linux/run.sh raspios:trixie dist/triib_1.8.0-1_arm64.deb - \
#       gptpd_0.2.5-1_arm64.deb avb-endpointd_0.8.0-1_arm64.deb
#
# PREVIOUS is - for none. IMAGE raspios:SUITE is Debian's SUITE with the
# Raspberry Pi archive added, as Raspberry Pi OS is, there being no image
# of it.
# TRIIB_TEST_SHOTS names a directory for the screenshot of the window.
set -euo pipefail

usage="usage: run.sh IMAGE PACKAGE [PREVIOUS [OWN...]]"
image=${1:?$usage}
package=$(readlink -f "${2:?$usage}")
previous=
[ "${3:--}" = - ] || previous=$(readlink -f "$3")
own=()
for file in "${@:4}"; do
    own+=("$(readlink -f "$file")")
done
here=$(cd "$(dirname "$0")" && pwd)
raspios=
case $image in
raspios:*)
    raspios=${image#raspios:}
    case $raspios in
    trixie) image=debian:13 ;;
    *) echo "run.sh: no Debian release for Raspberry Pi OS $raspios" >&2; exit 2 ;;
    esac
    ;;
esac

case $(basename "$package") in
*_amd64.deb | *.x86_64.rpm | *-x86_64.pkg.tar.*) platform=amd64 ;;
*_arm64.deb | *.aarch64.rpm | *-aarch64.pkg.tar.*) platform=arm64 ;;
*_riscv64.deb | *.riscv64.rpm | *-riscv64.pkg.tar.*) platform=riscv64 ;;
*) echo "run.sh: no architecture in $(basename "$package")" >&2; exit 2 ;;
esac
emulated=
[ "$platform" = "$(docker version -f '{{.Server.Arch}}')" ] || emulated=1

# The versions of avb-endpointd and gptpd the package should carry, where
# set, as in the release workflow.
options=(--rm --platform "linux/$platform" -e TRIIB_TEST_EMULATED="$emulated"
    -e TRIIB_TEST_RASPIOS="$raspios" -e TRIIB_TEST_DAEMONS -e AVB_ENDPOINTD_VERSION -e GPTPD_VERSION
    -v "$here:/tests:ro" -v "$package:/packages/$(basename "$package"):ro")
arguments=("/packages/$(basename "$package")")
if [ -n "$previous" ]; then
    options+=(-v "$previous:/packages/previous/$(basename "$previous"):ro")
    arguments+=("/packages/previous/$(basename "$previous")")
else
    arguments+=(-)
fi
for file in "${own[@]}"; do
    options+=(-v "$file:/packages/own/$(basename "$file"):ro")
    arguments+=("/packages/own/$(basename "$file")")
done
if [ -n "${TRIIB_TEST_SHOTS:-}" ]; then
    mkdir -p "$TRIIB_TEST_SHOTS"
    options+=(-v "$(readlink -f "$TRIIB_TEST_SHOTS"):/shots" -e TRIIB_TEST_SHOTS=/shots)
fi
docker run "${options[@]}" "$image" /tests/test-package.sh "${arguments[@]}"
