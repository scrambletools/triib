#!/usr/bin/env bash
# Installs a triib package in a fresh container, as root, and checks it as
# someone installing it would meet it: its dependencies alone are enough,
# the files and capabilities it sets up, each program, raw Ethernet as a
# regular user, the window under a headless Wayland compositor, and what
# removing it leaves behind. run.sh beside it starts the container.
#
#   test-package.sh PACKAGE [PREVIOUS [WITH...]]
#
# PACKAGE is a .deb, .rpm or Arch package. PREVIOUS, an older package of
# the same kind, or - for none, goes in first, so PACKAGE upgrades it.
# WITH, avb-endpointd's and gptpd's packages, go in with PACKAGE, or it goes without.
# TRIIB_TEST_EMULATED=1, for an architecture running under QEMU, leaves
# out raw Ethernet and the window. TRIIB_TEST_SHOTS names a directory for
# a screenshot of the window. TRIIB_TEST_RASPIOS names the Debian suite
# whose Raspberry Pi archive goes in first, making Raspberry Pi OS of
# Debian, where the Pi's versions of packages replace Debian's.
set -euo pipefail

usage="usage: test-package.sh PACKAGE [PREVIOUS [WITH...]]"
package=$(readlink -f "${1:?$usage}")
previous=
[ "${2:--}" = - ] || previous=$(readlink -f "$2")
with=()
for file in "${@:3}"; do
    with+=("$(readlink -f "$file")")
done
raspios=${TRIIB_TEST_RASPIOS:-}
# The key the Raspberry Pi archive is signed with, as Raspberry Pi OS's
# raspberrypi-archive-keyring carries it.
raspios_key=CF8A1AF502A2AA2D763BAE7E82B129927FA3303E
emulated=${TRIIB_TEST_EMULATED:-}
shots=${TRIIB_TEST_SHOTS:-}
id=run.triib
old_id=io.github.scrambletools.triib
programs=(triib triib-cli)
helpers=(/usr/lib/triib/triib-netraw)
daemons=${with[*]}
if [ -n "$daemons" ]; then
    programs+=(avb-endpointd)
    helpers+=(/usr/lib/avb-endpointd/avb-netraw)
fi

section() { printf '\n== %s\n' "$*"; }
fail() {
    printf 'FAIL: %s\n' "$*" >&2
    exit 1
}

case $package in
*.deb) kind=deb ;;
*.rpm) kind=rpm ;;
*.pkg.tar.*) kind=arch ;;
*) fail "not a package: $package" ;;
esac

# Only what each package depends on, none of what it recommends, so a
# dependency left out of a package shows.
install_package() {
    case $kind in
    deb) apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confold "$@" ;;
    rpm) dnf install -y --setopt=install_weak_deps=False "$@" ;;
    arch) pacman -U --noconfirm "$@" ;;
    esac
}
add_tools() {
    case $kind in
    deb) apt-get install -y --no-install-recommends "$@" ;;
    rpm) dnf install -y --setopt=install_weak_deps=False "$@" ;;
    arch) pacman -S --noconfirm --needed "$@" ;;
    esac
}
remove_package() {
    case $kind in
    deb) apt-get purge -y triib ;;
    rpm) dnf remove -y triib ;;
    arch) pacman -Rns --noconfirm triib ;;
    esac
}
installed_version() {
    case $kind in
    deb) dpkg-query -W -f '${Version}' triib ;;
    rpm) rpm -q --qf '%{VERSION}-%{RELEASE}' triib ;;
    arch) pacman -Q triib | cut -d' ' -f2 ;;
    esac
}
package_version() {
    case $kind in
    deb) dpkg-deb -f "$1" Version ;;
    rpm) rpm -qp --qf '%{VERSION}-%{RELEASE}' "$1" ;;
    arch) pacman -Qp "$1" | cut -d' ' -f2 ;;
    esac
}
package_name() {
    case $kind in
    deb) dpkg-deb -f "$1" Package ;;
    rpm) rpm -qp --qf '%{NAME}' "$1" ;;
    arch) pacman -Qp "$1" | cut -d' ' -f1 ;;
    esac
}
is_installed() {
    case $kind in
    deb) dpkg-query -W -f '${Status}' "$1" 2>/dev/null | grep -q 'ok installed' ;;
    rpm) rpm -q "$1" >/dev/null 2>&1 ;;
    arch) pacman -Q "$1" >/dev/null 2>&1 ;;
    esac
}
owner_of() {
    case $kind in
    deb) dpkg -S "$1" | cut -d: -f1 ;;
    rpm) rpm -qf --qf '%{NAME}' "$1" ;;
    arch) pacman -Qqo "$1" ;;
    esac
}

section "$(. /etc/os-release && echo "$PRETTY_NAME"), $(uname -m)"
case $kind in
deb)
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q
    ;;
arch)
    # A container may not allow pacman's Landlock sandbox.
    grep -q '^DisableSandbox' /etc/pacman.conf || sed -i 's/^\[options\]/&\nDisableSandbox/' /etc/pacman.conf
    pacman -Syu --noconfirm
    ;;
esac

if [ -n "$raspios" ]; then
    section "The Raspberry Pi archive, for Raspberry Pi OS $raspios"
    [ "$kind" = deb ] || fail "Raspberry Pi OS takes a .deb"
    apt-get install -y --no-install-recommends ca-certificates gpg
    # The archive's key as Raspberry Pi OS's raspberrypi-archive-keyring
    # carries it: the key the archive publishes on its own binds its name
    # with SHA-1, which Debian's apt no longer takes. The package comes
    # unchecked, so only a keyring holding that key alone, known by its
    # fingerprint, is used, and the archive is checked with it after.
    echo "deb [trusted=yes] https://archive.raspberrypi.com/debian/ $raspios main" \
        >/etc/apt/sources.list.d/raspi-keyring.list
    apt-get update -q
    (cd /tmp && apt-get download raspberrypi-archive-keyring)
    rm /etc/apt/sources.list.d/raspi-keyring.list
    dpkg-deb -x /tmp/raspberrypi-archive-keyring_*.deb /tmp/raspi-keyring
    keyring=$(find /tmp/raspi-keyring/usr/share/keyrings -name 'raspberrypi-archive-keyring.*' | head -1)
    [ -n "$keyring" ] || fail "raspberrypi-archive-keyring carries no keyring"
    keys=$(gpg --show-keys --with-colons "$keyring" | awk -F: '/^pub:/ { getline; print $10 }')
    [ "$keys" = "$raspios_key" ] || fail "raspberrypi-archive-keyring holds $keys, not $raspios_key alone"
    installed_keyring=/usr/share/keyrings/$(basename "$keyring")
    cp "$keyring" "$installed_keyring"
    cat >/etc/apt/sources.list.d/raspi.sources <<SOURCES
Types: deb
URIs: https://archive.raspberrypi.com/debian/
Suites: $raspios
Components: main
Signed-By: $installed_keyring
SOURCES
    apt-get purge -y --auto-remove gpg
    apt-get update -q
    apt-get install -y --no-install-recommends raspberrypi-archive-keyring
    apt-get full-upgrade -y --no-install-recommends
    apt-cache policy libc6 | sed -n 1,3p
fi

if [ -n "$previous" ]; then
    section "Install $(basename "$previous"), to upgrade from"
    install_package "$previous"
fi
section "Install $(basename "$package")"
install_package "$package" "${with[@]}" 2>&1 | tee /tmp/install.log
want=$(package_version "$package")
[ "$(installed_version)" = "$want" ] || fail "installed $(installed_version), not $want"
version=${want%-*}

section Files
for program in "${programs[@]}"; do
    [ -x "/usr/bin/$program" ] || fail "/usr/bin/$program is missing"
done
[ -x /usr/lib/triib/endpoint-check ] || fail "/usr/lib/triib/endpoint-check is missing"
for file in \
    "/usr/share/applications/$id.desktop" \
    "/usr/share/metainfo/$id.metainfo.xml" \
    "/usr/share/icons/hicolor/512x512/apps/$id.png" \
    "/usr/share/icons/hicolor/scalable/apps/$id.svg" \
    /usr/share/licenses/triib/LICENSE \
    /usr/share/licenses/triib/THIRD-PARTY-LICENSES.txt \
    /usr/share/licenses/triib/fonts/OFL.txt \
    /usr/share/avb-endpointd/models/triib.toml \
    /usr/share/avb-endpointd/models/triib.png; do
    [ -f "$file" ] || fail "$file is missing"
done
if [ -n "$daemons" ]; then
    for file in \
        /usr/lib/systemd/user/avb-endpointd@.service \
        /usr/lib/systemd/system/avb-link@.service \
        /usr/lib/systemd/system/avb-link-reset@.service \
        /usr/share/polkit-1/rules.d/50-avb-link.rules \
        /usr/share/licenses/avb-endpointd/LICENSE-MIT \
        /usr/share/avb-endpointd/models/avb-endpointd.toml \
        /usr/share/avb-endpointd/models/scramble-vendor.png; do
        [ -f "$file" ] || fail "$file is missing"
    done
fi
# triib's entities show triib's model, with its logo and version.
grep -q '^logo = "triib.png"$' /usr/share/avb-endpointd/models/triib.toml ||
    fail "triib's model names no logo"
grep -q '^firmware_version = "' /usr/share/avb-endpointd/models/triib.toml ||
    fail "triib's model has no version"
if [ -n "$daemons" ]; then
    for setting in tx-0/xps_cpus limit_min 'parent 1:1 fq_codel' set-eee; do
        grep -q "$setting" /usr/lib/systemd/system/avb-link@.service ||
            fail "avb-link@.service does not set $setting"
    done
    # Interrupt moderation is opt-in: avb-link@ reads a file in
    # /etc/avb-link where one is put there, and the package puts none.
    grep -qx 'EnvironmentFile=-/etc/avb-link/%i.conf' /usr/lib/systemd/system/avb-link@.service ||
        fail "avb-link@.service reads no /etc/avb-link file"
    [ ! -e /etc/avb-link ] || fail "the package puts /etc/avb-link in place"
    grep -q '^ExecStart=/usr/bin/avb-endpointd --interface %i$' /usr/lib/systemd/user/avb-endpointd@.service ||
        fail "avb-endpointd@.service does not run /usr/bin/avb-endpointd"
    /usr/bin/avb-endpointd --version || fail "avb-endpointd does not run"
    # These come in as dependencies: ethtool and iproute2's tc for
    # avb-link@, RealtimeKit for host entities' realtime stream threads.
    command -v ethtool >/dev/null || fail "ethtool did not come in with triib"
    command -v tc >/dev/null || fail "tc did not come in with triib"
fi
# ALSA's default device is PipeWire, which triib's audio goes to.
if [ "$kind" = deb ]; then
    is_installed pipewire-alsa || fail "pipewire-alsa did not come in with triib"
fi
[ -z "$daemons" ] || [ -f /usr/share/dbus-1/system-services/org.freedesktop.RealtimeKit1.service ] ||
    fail "RealtimeKit did not come in with triib"
echo "all there"

if [ -z "$daemons" ]; then
    section "No daemons"
    for name in avb-endpointd gptpd; do
        [ ! -e "/usr/bin/$name" ] || fail "the package brought $name"
    done
    echo "neither avb-endpointd nor gptpd"
else
    section gptpd
    for file in /usr/lib/systemd/system/gptpd@.service /usr/share/polkit-1/rules.d/50-gptpd.rules \
        /usr/lib/sysusers.d/gptpd.conf /usr/share/licenses/gptpd/LICENSE-MIT; do
        [ -f "$file" ] || fail "$file is missing"
    done
    grep -q '^ExecStart=/usr/bin/gptpd %i$' /usr/lib/systemd/system/gptpd@.service ||
        fail "gptpd@.service does not run /usr/bin/gptpd"
    /usr/bin/gptpd --version || fail "gptpd does not run"
    getent group gptpd >/dev/null || fail "installing made no gptpd group"
    echo "gptpd and its group are there"
fi
for file in "${with[@]}"; do
    name=$(package_name "$file")
    owner=$(owner_of "/usr/bin/$name")
    [ "$owner" = "$name" ] || fail "/usr/bin/$name belongs to $owner, not $name"
    echo "/usr/bin/$name belongs to $name's package"
done

# Releases up to 1.1.1 installed these under the old app ID, and up to
# 1.2.0 ran ptp4l with units of their own.
if [ -n "$previous" ]; then
    section "What the upgrade replaced"
    old=$(find /usr/share/applications /usr/share/metainfo /usr/share/icons -name "$old_id.*")
    [ -z "$old" ] || fail "upgrading left $old"
    echo "nothing left of $old_id"
    old=$(find /usr/lib/systemd/system /usr/share/polkit-1/rules.d -name '*triib-ptp4l*')
    [ -z "$old" ] || fail "upgrading left $old"
    echo "nothing left of the ptp4l units"
    # Up to 1.3.0 host entities ran in triib-endpointd, with triib's own
    # helper and link units.
    old=$(find /usr/bin /usr/lib/triib /usr/lib/systemd/system /usr/share/polkit-1/rules.d \
        -name 'triib-endpointd' -o -name 'triib-link*')
    [ -z "$old" ] || fail "upgrading left $old"
    echo "nothing left of triib-endpointd"
fi

# Only the helpers hold the capability; the programs get raw
# sockets from them.
section Capabilities
for helper in "${helpers[@]}"; do
    capabilities=$(getcap "$helper")
    echo "$capabilities"
    grep -Eq 'cap_net_raw[+=]ep' <<<"$capabilities" || fail "$helper lacks CAP_NET_RAW"
done
for program in "${programs[@]}"; do
    [ -z "$(getcap "/usr/bin/$program")" ] || fail "/usr/bin/$program holds a capability"
done

# A container's interfaces have no PTP hardware clock, so installing must
# have said so.
section "No interface for host entities"
grep -q 'requires an AVB Ethernet' /tmp/install.log ||
    fail "installing did not say that no interface can carry host entities"
echo "said so as it installed"

# Installing says what it changes on the system and why.
section "What installing changes"
explained=(CAP_NET_RAW avb-endpointd)
for said in "${explained[@]}"; do
    grep -q "$said" /tmp/install.log || fail "installing did not explain $said"
done
echo "explained as it installed"

section "Shared libraries"
for program in "${programs[@]}"; do
    missing=$(ldd "/usr/bin/$program" | grep 'not found' || true)
    [ -z "$missing" ] || fail "/usr/bin/$program needs libraries the package does not bring: $missing"
done
libraries=$(ldconfig -p)
for library in $(grep -aoE 'lib(X[A-Za-z0-9-]+|xkb[a-z0-9-]+|wayland-client)\.so\.[0-9]+' /usr/bin/triib | sort -u) libvulkan.so.1; do
    [[ $libraries == *"$library "* ]] || fail "triib loads $library as it runs, which the package does not bring"
done
echo "all found"

section "Each program, as a regular user"
command -v runuser >/dev/null || add_tools util-linux >/dev/null
command -v useradd >/dev/null || add_tools shadow-utils >/dev/null
useradd -m tester
as_tester() { runuser -u tester -- "$@"; }
# triib's programs carry its version; avb-endpointd and gptpd their own
# releases', AVB_ENDPOINTD_VERSION and GPTPD_VERSION where given, as the
# release workflow does.
for program in "${programs[@]}" ${daemons:+gptpd}; do
    case $program in
    avb-endpointd) want_version=${AVB_ENDPOINTD_VERSION:-} ;;
    gptpd) want_version=${GPTPD_VERSION:-} ;;
    *) want_version=$version ;;
    esac
    printed=$(as_tester "/usr/bin/$program" --version)
    echo "$printed"
    if [ -n "$want_version" ]; then
        [ "$printed" = "$program $want_version" ] ||
            fail "$program --version printed '$printed', not '$program $want_version'"
    else
        [[ $printed =~ ^$program\ [0-9]+\.[0-9]+\.[0-9]+$ ]] ||
            fail "$program --version printed '$printed', not '$program' and a version"
    fi
done

if [ -z "$emulated" ]; then
    section "Raw Ethernet, as a regular user"
    listing=$(as_tester triib-cli interfaces)
    echo "$listing"
    grep -qx 'raw Ethernet: ready' <<<"$listing" || fail "triib-cli has no raw Ethernet as a regular user"
    interface=$(sed -n '2{s/ .*//;p}' <<<"$listing")
    if [ -n "$interface" ] && [ "$interface" != "no" ]; then
        as_tester triib-cli discover "$interface" 1 || fail "triib-cli could not discover on $interface"
    fi

    section "The window, under X11"
    case $kind in
    deb) add_tools xvfb x11-utils procps >/dev/null ;;
    rpm) add_tools xorg-x11-server-Xvfb xwininfo procps-ng >/dev/null ;;
    arch) add_tools xorg-server-xvfb xorg-xwininfo procps-ng >/dev/null ;;
    esac
    install -d -m 1777 /tmp/.X11-unix
    as_tester Xvfb :9 -screen 0 1280x800x24 >/tmp/xvfb.log 2>&1 &
    for _ in $(seq 50); do
        [ -S /tmp/.X11-unix/X9 ] && break
        sleep 0.2
    done
    as_tester env DISPLAY=:9 triib >/tmp/triib.log 2>&1 &
    shown=
    for _ in $(seq 60); do
        sleep 0.5
        windows=$(DISPLAY=:9 xwininfo -root -tree || true)
        if [[ $windows == *"\"$id\""* ]]; then
            shown=1
            break
        fi
        pgrep -x -u tester triib >/dev/null || break
    done
    sleep 3
    [ -n "$shown" ] && pgrep -x -u tester triib >/dev/null || {
        cat /tmp/xvfb.log /tmp/triib.log
        fail "triib's window did not open and stay open under X11"
    }
    echo "the window opened"
    pkill -x -u tester triib || true
    pkill -x -u tester Xvfb || true
    while pgrep -x -u tester triib >/dev/null; do sleep 0.2; done

    # sway, as its IPC names the windows open, and grim for the picture.
    section "The window, under a headless Wayland compositor"
    case $kind in
    deb) add_tools sway grim procps >/dev/null ;;
    rpm) add_tools sway grim procps-ng >/dev/null ;;
    arch) add_tools sway grim procps-ng >/dev/null ;;
    esac
    # Arch's sway carries CAP_SYS_NICE, which a container cannot grant,
    # so it would not start at all.
    setcap -r "$(command -v sway)" 2>/dev/null || true
    runtime=/tmp/runtime-tester
    install -d -m 700 -o tester -g tester "$runtime"
    printf 'output HEADLESS-1 resolution 1280x800\n' >/tmp/sway.conf
    session=(env XDG_RUNTIME_DIR="$runtime" WLR_BACKENDS=headless WLR_RENDERER=pixman
        WLR_LIBINPUT_NO_DEVICES=1)
    # Older sway will not start where NVIDIA's driver is loaded, which a
    # container sees of its host.
    as_tester "${session[@]}" sway --unsupported-gpu -c /tmp/sway.conf >/tmp/sway.log 2>&1 &
    for _ in $(seq 50); do
        display=$(cd "$runtime" && ls wayland-[0-9] 2>/dev/null | head -1 || true)
        ipc=$(ls "$runtime"/sway-ipc.*.sock 2>/dev/null | head -1 || true)
        [ -n "$display" ] && [ -n "$ipc" ] && break
        sleep 0.2
    done
    [ -n "$display" ] && [ -n "$ipc" ] || {
        cat /tmp/sway.log
        fail "sway did not start"
    }
    session+=(WAYLAND_DISPLAY="$display" SWAYSOCK="$ipc")
    as_tester "${session[@]}" triib >/tmp/triib.log 2>&1 &
    shown=
    for _ in $(seq 60); do
        if as_tester "${session[@]}" swaymsg -t get_tree | grep -q "\"app_id\": \"$id\""; then
            shown=1
            break
        fi
        pgrep -x -u tester triib >/dev/null || break
        sleep 0.5
    done
    [ -n "$shown" ] || {
        cat /tmp/triib.log
        fail "triib's window did not open"
    }
    # Running a few seconds on, and drawing more than a blank window.
    sleep 5
    pgrep -x -u tester triib >/dev/null || {
        cat /tmp/triib.log
        fail "triib quit after opening its window"
    }
    as_tester "${session[@]}" grim -t ppm /tmp/window.ppm
    if [ -n "$shots" ]; then
        as_tester "${session[@]}" grim -t png - >"$shots/$(. /etc/os-release && echo "$ID-${VERSION_ID:-rolling}")-$(uname -m)-$kind.png"
    fi
    values=$(tail -c +100 /tmp/window.ppm | od -An -v -tu1 | tr -s ' ' '\n' | sort -u | wc -l)
    [ "$values" -gt 32 ] || fail "triib's window looks blank"
    echo "the window opened and drew"
    pkill -x -u tester triib || true
    pkill -x -u tester sway || true
fi

section Remove
remove_package
leftovers=()
for path in /usr/bin/triib /usr/bin/triib-cli /usr/lib/triib \
    /usr/share/avb-endpointd/models/triib.toml \
    "/usr/share/applications/$id.desktop" "/usr/share/metainfo/$id.metainfo.xml"; do
    [ -e "$path" ] && leftovers+=("$path")
done
# Purging a Debian package, or removing with pacman's -n, takes the
# configuration an older release installed too; RPM keeps a changed one
# as .rpmsave.
if [ "$kind" != rpm ] && [ -e /etc/triib ]; then
    leftovers+=(/etc/triib)
fi
[ ${#leftovers[@]} -eq 0 ] || fail "removing left ${leftovers[*]}"
echo "nothing left"
for program in ${daemons:+avb-endpointd gptpd}; do
    "/usr/bin/$program" --version || fail "removing triib took $program, which other apps use"
done

section "Passed: $(basename "$package")"
