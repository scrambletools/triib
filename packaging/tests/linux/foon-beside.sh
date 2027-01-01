#!/usr/bin/env bash
set -eu
fail() { echo "FAIL: $*" >&2; exit 1; }
cd /w
if command -v apt-get >/dev/null; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q >/dev/null
    . /etc/os-release
    foon=(foon/foon_*."$ID$VERSION_ID"_*.deb foon/avb-endpointd_*.deb foon/gptpd_*.deb)
    triib=(triib/triib_*.deb triib/avb-endpointd_*.deb triib/gptpd_*.deb)
    old=(old/triib_*.deb)
    add() { apt-get install -y "${@/#/./}" >/tmp/log 2>&1 || { tail -30 /tmp/log; return 1; }; grep -A3 REMOVED /tmp/log || true; }
    del() { apt-get purge -y triib foon avb-endpointd gptpd >/dev/null 2>&1 || true; }
    has() { [ "$(dpkg-query -W -f '${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }
elif command -v dnf >/dev/null; then
    foon=(foon/foon-*.rpm foon/avb-endpointd-*.rpm foon/gptpd-*.rpm)
    triib=(triib/triib-*.rpm triib/avb-endpointd-*.rpm triib/gptpd-*.rpm)
    old=(old/triib-*.rpm)
    add() { dnf install -y "${@/#/./}" >/tmp/log 2>&1 || { tail -30 /tmp/log; return 1; }; grep -iA3 "^Removing\|^Replacing\|replacing" /tmp/log || true; }
    del() { dnf remove -y triib foon avb-endpointd gptpd >/dev/null 2>&1 || true; }
    has() { rpm -q "$1" >/dev/null; }
else
    grep -q '^DisableSandbox' /etc/pacman.conf || sed -i 's/^\[options\]/&\nDisableSandbox/' /etc/pacman.conf
    pacman -Syu --noconfirm --needed base-devel git >/dev/null
    (. foon/PKGBUILD && printf '%s\n' "${depends[@]}" "${makedepends[@]}" | grep -v '^avb-endpointd' | xargs pacman -S --noconfirm --needed >/dev/null)
    useradd -m builder
    b=$(mktemp -d); cp foon/PKGBUILD "$b/"; chown -R builder "$b"
    (cd "$b" && runuser -u builder -- makepkg --nodeps --nocheck --noconfirm 2>&1 | tail -5)
    foon=("$b"/foon-[0-9]*.pkg.tar.* triib/avb-endpointd-*.zst triib/gptpd-*.zst)
    triib=(triib/triib-*.zst triib/avb-endpointd-*.zst triib/gptpd-*.zst)
    old=()
    add() { pacman -U --noconfirm "$@" >/tmp/log 2>&1 || { tail -30 /tmp/log; return 1; }; grep -i "removing" /tmp/log || true; }
    del() { pacman -Rns --noconfirm foon triib avb-endpointd gptpd >/dev/null 2>&1 || true; }
    has() { pacman -Q "$1" >/dev/null 2>&1; }
fi
both() {
    for name in triib foon avb-endpointd gptpd; do has "$name" || fail "$1: $name is missing"; done
    triib-cli --version
    [ "$(triib --version | grep -c '2\.0\.0')" = 1 ] || fail "$1: triib does not run as 2.0.0"
    [ "$(foon --version | grep -c '1\.0\.0')" = 1 ] || fail "$1: foon does not run as 1.0.0"
    getcap /usr/lib/triib/triib-netraw | grep -q cap_net_raw || fail "$1: triib-netraw lacks CAP_NET_RAW"
    getcap /usr/lib/avb-endpointd/avb-netraw | grep -q cap_net_raw || fail "$1: avb-netraw lacks CAP_NET_RAW"
    echo "PASSED: $1"
}
if [ -e "${old[0]:-/none}" ]; then
    add "${old[@]}"; add "${foon[@]}" || true
    if has triib && has foon; then echo "1.8.0: both"; else echo "1.8.0 with foon: triib $(has triib && echo stays || echo is removed), foon $(has foon && echo in || echo refused)"; fi
    del
    add "${old[@]}"; add "${triib[@]}"; add "${foon[@]}"; both "1.8.0, then 2.0.0, then foon"; del
fi
add "${triib[@]}"; add "${foon[@]}"; both "2.0.0, then foon"; del
add "${foon[@]}"; add "${triib[@]}"; both "foon, then 2.0.0"
