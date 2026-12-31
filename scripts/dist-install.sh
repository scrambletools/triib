#!/usr/bin/env bash
# Installs a built triib and triib-cli and their data files into a system
# layout, for packages: the binaries, desktop entry, icons when there are
# any, AppStream metadata and licenses, and the check the packages run as
# they install for an interface that can carry host entities. Host
# entities run in avb-endpointd, which installs with its own
# scripts/dist-install.sh, as do its avb-netraw and the link units.
# triib-netraw, which opens triib's raw sockets, needs CAP_NET_RAW.
#
#   scripts/dist-install.sh BINARY_DIR [DESTDIR] [PREFIX]
#
# BINARY_DIR holds triib, triib-cli and triib-netraw from a release build made with
# TRIIB_PRODUCTION=1. DESTDIR is the staging root (empty for a direct
# install) and PREFIX defaults to /usr. With FFMPEG_DIR set to an FFmpeg
# from scripts/ffmpeg-build.sh, which the video preview was built
# against, its libraries go in PREFIX/lib/triib, where triib looks.
set -euo pipefail

binaries=${1:?usage: dist-install.sh BINARY_DIR [DESTDIR] [PREFIX]}
destdir=${2:-}
prefix=${3:-/usr}
root=$(cd "$(dirname "$0")/.." && pwd)
id=run.triib
share="$destdir$prefix/share"

install -Dm755 "$binaries/triib" "$destdir$prefix/bin/triib"
install -Dm755 "$binaries/triib-cli" "$destdir$prefix/bin/triib-cli"
install -Dm755 "$binaries/triib-netraw" "$destdir$prefix/lib/triib/triib-netraw"
install -Dm755 "$root/packaging/linux/endpoint-check" "$destdir$prefix/lib/triib/endpoint-check"
if [ -n "${FFMPEG_DIR:-}" ]; then
    for library in avcodec avdevice avfilter avformat avutil swresample swscale; do
        soname=$(readelf -d "$FFMPEG_DIR/lib/lib$library.so" | sed -n 's/.*(SONAME).*\[\(.*\)\]/\1/p')
        install -Dm644 "$FFMPEG_DIR/lib/$soname" "$destdir$prefix/lib/triib/$soname"
    done
    for license in "$FFMPEG_DIR"/share/licenses/ffmpeg/*; do
        install -Dm644 "$license" "$share/licenses/triib/ffmpeg/${license##*/}"
    done
fi
install -Dm644 "$root/data/$id.desktop" "$share/applications/$id.desktop"
install -Dm644 "$root/data/$id.metainfo.xml" "$share/metainfo/$id.metainfo.xml"
if [ -d "$root/data/icons" ]; then
    (cd "$root/data/icons" && find hicolor -type f) | while read -r icon; do
        install -Dm644 "$root/data/icons/$icon" "$share/icons/$icon"
    done
fi
# triib's model for avb-endpointd, which its entities show controllers:
# with triib's version, and triib's app icon as its logo.
models="$share/avb-endpointd/models"
version=$(sed -n 's/^version = "\(.*\)"$/\1/p' "$root/Cargo.toml" | head -n 1)
icon="$root/data/icons/hicolor/128x128/apps/$id.png"
install -d "$models"
{
    cat "$root/packaging/linux/models/triib.toml"
    echo "firmware_version = \"$version\""
    if [ -f "$icon" ]; then
        echo 'logo = "triib.png"'
    fi
} >"$models/triib.toml"
chmod 0644 "$models/triib.toml"
if [ -f "$icon" ]; then
    install -m644 "$icon" "$models/triib.png"
fi
install -Dm644 "$root/LICENSE" "$share/licenses/triib/LICENSE"
install -Dm644 "$root/packaging/third-party/THIRD-PARTY-LICENSES.txt" \
    "$share/licenses/triib/THIRD-PARTY-LICENSES.txt"
for font_license in OFL.txt LICENSE-MaterialSymbols.txt; do
    install -Dm644 "$root/packaging/licenses/$font_license" \
        "$share/licenses/triib/fonts/$font_license"
done
install -Dm644 "$root/README.md" "$share/doc/triib/README.md"
