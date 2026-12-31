#!/bin/sh
# Stops and removes what older releases ran ptp4l with, and grants triib-netraw CAP_NET_RAW.
if [ -n "${DPKG_MAINTSCRIPT_PACKAGE:-}" ]; then
    for config in ptp4l-gptp.cfg ptp4l-lite.cfg; do
        dpkg-maintscript-helper rm_conffile "/etc/triib/$config" 1.3.0-1~ -- "$@" || exit 1
    done
    rmdir /etc/triib 2>/dev/null || true
fi
program=/usr/lib/triib/triib-netraw
if ! setcap cap_net_raw+ep "$program"; then
    echo "triib: could not grant $program CAP_NET_RAW; run: sudo setcap cap_net_raw+ep $program" >&2
fi
cat <<'EOF'
triib: to reach AVB and Milan devices, this package gives
/usr/lib/triib/triib-netraw CAP_NET_RAW, so only that small helper opens
raw network sockets, and triib and triib-cli run without root.
This computer's own AVB entities also need two packages triib shares with
other apps, avb-endpointd and gptpd, which triib's downloads bring.
EOF
if [ -n "${2:-}" ] && [ -z "${DPKG_MAINTSCRIPT_PACKAGE:-}" ] && command -v vercmp >/dev/null && [ "$(vercmp "${2%-*}" 1.8.0)" -le 0 ]; then
    archive=triib-${1%-*}-arch-$(uname -m)
    cat <<EOF

triib $2 had gptpd and avb-endpointd inside it. To keep this computer's own
AVB entities, install them as packages of their own:

  curl -fL https://github.com/scrambletools/triib/releases/download/v${1%-*}/$archive.tar.gz | tar -xz --exclude='triib-${1%-*}-1-*'
  sh $archive/install.sh

EOF
fi
if [ -d /run/systemd/system ]; then
    systemctl daemon-reload || true
    # Started, never enabled, so one runs until stopped or a reboot.
    systemctl stop 'triib-ptp4l-gptp@*.service' 'triib-ptp4l-lite@*.service' 2>/dev/null || true
fi
/usr/lib/triib/endpoint-check || true
exit 0
