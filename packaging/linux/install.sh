#!/bin/sh
# Installs the packages beside this script, except any already installed in a newer version.
set -eu
cd "$(dirname "$0")"

sudo=
if [ "$(id -u)" != 0 ]; then
    command -v sudo >/dev/null || { echo "Run this as root." >&2; exit 1; }
    sudo=sudo
fi

if command -v apt-get >/dev/null; then kind=deb
elif command -v dnf >/dev/null; then kind=rpm
elif command -v pacman >/dev/null; then kind='pkg.tar.*'
else
    echo "This needs apt, dnf or pacman." >&2
    exit 1
fi

newer_installed() {
    case $kind in
    deb)
        name=$(dpkg-deb -f "$1" Package)
        version=$(dpkg-deb -f "$1" Version)
        installed=$(dpkg-query -W -f '${db:Status-Status} ${Version}\n' "$name" 2>/dev/null | sed -n 's/^installed //p' | head -n 1)
        [ -n "$installed" ] && dpkg --compare-versions "$installed" gt "$version"
        ;;
    rpm)
        format='%{EPOCHNUM}:%{VERSION}-%{RELEASE}\n'
        name=$(rpm -qp --nosignature --qf '%{NAME}' "$1")
        version=$(rpm -qp --nosignature --qf "$format" "$1")
        installed=$(rpm -q --qf "$format" "$name" 2>/dev/null | tail -n 1) || return 1
        case $installed in *"not installed"*) return 1 ;; esac
        [ "$(rpm --eval "%{lua:print(rpm.vercmp('$installed', '$version'))}")" = 1 ]
        ;;
    *)
        described=$(LC_ALL=C pacman -Qp "$1" 2>/dev/null)
        name=${described% *}
        version=${described##* }
        installed=$(LC_ALL=C pacman -Q "$name" 2>/dev/null) || return 1
        installed=${installed##* }
        [ "$(vercmp "$installed" "$version")" = 1 ]
        ;;
    esac
}

set --
found=
for file in ./*.$kind; do
    case $file in *.sig) continue ;; esac
    [ -e "$file" ] || continue
    found=1
    if newer_installed "$file"; then
        echo "Keeping $name $installed, which is newer than $version."
    else
        set -- "$@" "$file"
    fi
done
if [ -z "$found" ]; then
    echo "There are no packages here for this system." >&2
    exit 1
fi
if [ $# = 0 ]; then
    echo "Everything here is installed already."
    exit 0
fi

case $kind in
deb) $sudo apt-get install "$@" ;;
rpm) $sudo dnf install "$@" ;;
*) $sudo pacman -U "$@" ;;
esac
