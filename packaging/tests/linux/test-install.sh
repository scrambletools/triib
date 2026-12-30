#!/usr/bin/env bash
# Run by run-install.sh, as root in a fresh container.
set -eu

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

if command -v apt-get >/dev/null; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -q
    add() { apt-get install -y --no-remove "$@"; }
    has() { [ "$(dpkg-query -W -f '${db:Status-Status}' "$1" 2>/dev/null)" = installed ]; }
    versions() { dpkg-query -W -f '${Package} ${Version}\n' "$@"; }
elif command -v dnf >/dev/null; then
    add() { dnf install -y "$@"; }
    command -v gzip >/dev/null || add tar gzip
    has() { rpm -q "$1" >/dev/null; }
    versions() { rpm -q "$@"; }
else
    grep -q '^DisableSandbox' /etc/pacman.conf || sed -i 's/^\[options\]/&\nDisableSandbox/' /etc/pacman.conf
    pacman -Syu --noconfirm
    add() { pacman -U --noconfirm "$@"; }
    has() { pacman -Q "$1" >/dev/null 2>&1; }
    versions() { pacman -Q "$@"; }
fi

cd "$(mktemp -d)"
names=(triib avb-endpointd gptpd)
[ $# -eq 0 ] || add "$@"
for file in "$@"; do
    name=$(basename "$file" | sed 's/[-_][0-9].*//')
    [[ " ${names[*]} " == *" $name "* ]] || names+=("$name")
done
version_of() { versions "$1" 2>/dev/null | sed 's/.*[ -]\([0-9][^ ]*-[0-9][^ ]*\)$/\1/'; }
before=$(for name in avb-endpointd gptpd; do ! has "$name" || version_of "$name"; done)
tar -xf /download/triib-*.tar.gz
for turn in first second; do
    yes | sh ./triib-*/install.sh
    for name in "${names[@]}"; do
        has "$name" || fail "$name is not installed after the $turn run"
    done
done
after=$(for name in avb-endpointd gptpd; do version_of "$name"; done)
if [ -n "$before" ]; then
    while read -r old new; do
        [ "$(printf '%s\n' "$old" "$new" | sort -V | tail -1)" = "$new" ] || fail "a daemon went from $old to $new"
    done < <(paste -d' ' <(echo "$before") <(echo "$after"))
fi
getcap /usr/lib/triib/triib-netraw | grep -q cap_net_raw || fail "triib-netraw lacks CAP_NET_RAW"
versions "${names[@]}"
echo "Passed"
