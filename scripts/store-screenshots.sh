#!/usr/bin/env bash
# Draws the Mac App Store's screenshots into OUT: that edition's window on
# a made-up stage network (crates/triib/src/store_pictures.rs), at two
# pixels to a point and without transparency, in RGB, as App Store Connect asks.
#
#   scripts/store-screenshots.sh [OUT]
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$root/target/store-screenshots}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir -p "$out"
cd "$root"
STORE_PICTURE=$work/store PICTURE_ACCENT='#757575' \
  cargo test -q -p triib --features app-store --bin triib -- \
  --ignored --exact store_pictures::pictures
for picture in "$work"/store-*-tiny-skia.png; do
  name=$(basename "$picture" -tiny-skia.png)
  # ImageMagick 7, or 6 as Debian has it.
  "$(command -v magick || command -v convert)" "$picture" -alpha off -strip "PNG24:$out/${name#store-}.png"
done
echo "Drew the screenshots in $out"
