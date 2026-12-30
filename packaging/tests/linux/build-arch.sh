#!/usr/bin/env bash
# Builds the Arch package from packaging/arch/triib, as someone using the
# PKGBUILD would, but from SOURCE, an archive of this tree, rather than
# the tag's, in a fresh Arch container. run.sh then tests the package.
#
#   git archive --prefix=triib-1.8.0/ -o triib-1.8.0.tar.gz HEAD
#   docker run --rm -v "$PWD:/work" -w /work archlinux:latest \
#       packaging/tests/linux/build-arch.sh triib-1.8.0.tar.gz dist-arch
#
# RECIPE=omarchy builds packaging/omarchy's PKGBUILD instead.
# The archive's name and folder must carry the PKGBUILD's pkgver.
set -euo pipefail

source_archive=$(readlink -f "${1:?usage: build-arch.sh SOURCE OUT}")
out=${2:?usage: build-arch.sh SOURCE OUT}
recipe=$(cd "$(dirname "$0")/../../${RECIPE:-arch/triib}" && pwd)

# A container may not allow pacman's Landlock sandbox.
grep -q '^DisableSandbox' /etc/pacman.conf || sed -i 's/^\[options\]/&\nDisableSandbox/' /etc/pacman.conf
pacman -Syu --noconfirm --needed base-devel
# makepkg runs as a regular user, so the dependencies go in first, but
# avb-endpointd, which no repository has and the build does not need.
# shellcheck source=/dev/null disable=SC2154
(. "$recipe/PKGBUILD" &&
    printf '%s\n' "${depends[@]}" "${makedepends[@]}" | grep -v '^avb-endpointd' |
    xargs pacman -S --noconfirm --needed)
useradd -m builder
build=$(mktemp -d)
cp "$recipe/PKGBUILD" "$recipe/triib.install" "$source_archive" "$build/"
chown -R builder "$build"
mkdir -p "$out"
(cd "$build" && runuser -u builder -- makepkg --nodeps --nocheck --noconfirm)
cp "$build"/triib-[0-9]*.pkg.tar.* "$out/"
ls -l "$out"
