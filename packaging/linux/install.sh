#!/bin/sh
# Installs the packages beside this script, except any already installed in a newer version.
set -eu
cd "$(dirname "$0")"

sudo=
if [ "$(id -u)" != 0 ]; then
    command -v sudo >/dev/null || { echo "Run this as root." >&2; exit 1; }
    sudo=sudo
fi

kind=
for file in ./*.deb ./*.rpm ./*.pkg.tar.*; do
    [ -e "$file" ] || continue
    case $file in
    *.sig) continue ;;
    *.deb) this=deb needs=apt-get ;;
    *.rpm) this=rpm needs=dnf ;;
    *) this='pkg.tar.*' needs=pacman ;;
    esac
    if [ "${kind:-$this}" != "$this" ]; then
        echo "The packages here are for different systems." >&2
        exit 1
    fi
    kind=$this
    tool=$needs
done
if [ -z "$kind" ]; then
    echo "There are no packages here." >&2
    exit 1
fi
if ! command -v "$tool" >/dev/null; then
    echo "These packages need $tool, which this computer doesn't have." >&2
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
        [ "${installed% *}" = "$name" ] || return 1
        installed=${installed##* }
        [ "$(vercmp "$installed" "$version")" = 1 ]
        ;;
    esac
}

set --
names=
for file in ./*.$kind; do
    case $file in *.sig) continue ;; esac
    [ -e "$file" ] || continue
    if newer_installed "$file"; then
        echo "Keeping $name $installed, which is newer than $version."
    else
        set -- "$@" "$file"
        names="$names $name"
    fi
done
if [ $# = 0 ]; then
    echo "Everything here is installed already."
    exit 0
fi

in_the_way() {
    case $kind in
    deb) LC_ALL=C apt-get install -s "$@" 2>/dev/null | sed -n 's/^Remv \([^ :]*\).*/\1/p' ;;
    rpm)
        $sudo env LC_ALL=C rpm -U --test --nosignature "$@" 2>&1 |
            sed -n 's/.* \(conflicts with\|is obsoleted by\) (installed) \(.*\)-[^-]*-[^-]*$/\2/p'
        ;;
    *)
        LC_ALL=C pacman -Qi 2>/dev/null | awk -v new="$names " '
            /^Name / { name = $3 }
            /^Conflicts With / {
                for (i = 4; i <= NF; i++)
                    if (index(new, " " $i " ") && !index(new, " " name " ")) print name
            }'
        ;;
    esac
}

apps=$(in_the_way "$@" | sort -u | paste -sd ' ' -)
if [ -n "$apps" ]; then
    echo "Nothing was changed, because these packages conflict with the installed version of: $apps" >&2
    echo "Update $apps first, then run this again." >&2
    exit 1
fi

case $kind in
deb) $sudo apt-get install --no-remove "$@" ;;
rpm) $sudo dnf install "$@" ;;
*) $sudo pacman -U "$@" ;;
esac
