#!/usr/bin/env bash
# Builds the FFmpeg that triib's Linux packages and its Mac app carry for
# the video preview: its LGPL libraries alone, shared, with H.264's and
# MJPEG's decoders and nothing else, from SOURCE, which is cloned from
# FFmpeg's tag when it is not there:
#
#   scripts/ffmpeg-build.sh SOURCE PREFIX [TARGET]
#
# TARGET, a GNU triple such as riscv64-linux-gnu, cross-compiles with its
# GCC; on a Mac, x86_64-apple-darwin or aarch64-apple-darwin builds for
# that architecture with Xcode's clang. PREFIX is then the FFMPEG_DIR
# that ffmpeg-sys-next, scripts/dist-install.sh and
# packaging/macos/bundle.sh take. x86 builds need nasm.
set -euo pipefail

version=9.1
source=${1:?usage: ffmpeg-build.sh SOURCE PREFIX [TARGET]}
prefix=${2:?usage: ffmpeg-build.sh SOURCE PREFIX [TARGET]}
target=${3:-}

if [ ! -d "$source" ]; then
  git -c advice.detachedHead=false clone -q --depth 1 --branch "n$version" https://github.com/FFmpeg/FFmpeg.git "$source"
fi
source=$(cd "$source" && pwd)
mkdir -p "$prefix"
prefix=$(cd "$prefix" && pwd)

# shellcheck disable=SC2054
options=(
  --enable-shared
  --disable-static
  --disable-programs
  --disable-doc
  --disable-debug
  --disable-everything
  --enable-decoder=h264,mjpeg
  --enable-parser=h264,mjpeg
  --disable-avdevice
  --disable-avfilter
  --disable-swresample
  --disable-network
  --disable-autodetect
)
cross=()
if [ "$(uname -s)" = Darwin ]; then
  # As old a macOS as triib.app runs on.
  cross=(--extra-cflags=-mmacosx-version-min=11.0 --extra-ldflags=-mmacosx-version-min=11.0)
  if [ -n "$target" ]; then
    cross+=(--enable-cross-compile --arch="${target%%-*}" --target-os=darwin --cc="clang -arch ${target%%-*}")
  fi
elif [ -n "$target" ]; then
  cross=(--enable-cross-compile --cross-prefix="$target-" --arch="${target%%-*}" --target-os=linux)
fi

build=$(mktemp -d)
(cd "$build" && "$source/configure" --prefix="$prefix" "${options[@]}" "${cross[@]}" && make -j"$(getconf _NPROCESSORS_ONLN)" && make install)
rm -rf "$build"

# Each library finds the others beside it in /usr/lib/triib; bundle.sh
# points the Mac's at the app's Frameworks.
if [ "$(uname -s)" = Linux ]; then
  for library in "$prefix"/lib/lib*.so.*; do
    # shellcheck disable=SC2016
    [ -L "$library" ] || patchelf --set-rpath '$ORIGIN' "$library"
  done
fi

licenses=$prefix/share/licenses/ffmpeg
mkdir -p "$licenses"
cp "$source/COPYING.LGPLv2.1" "$source/LICENSE.md" "$licenses/"
{
  echo "FFmpeg $(cat "$source/RELEASE"), from https://github.com/FFmpeg/FFmpeg"
  echo "(its source is beside triib's packages in each release), built by"
  echo "triib's scripts/ffmpeg-build.sh with:"
  echo
  printf '  %s\n' "${options[@]}"
} >"$licenses/SOURCE"
