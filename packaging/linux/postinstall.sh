#!/bin/sh
# Lets triib, triib-cli and avb-endpointd send and receive raw Ethernet
# without root, through triib-netraw and avb-netraw, granted CAP_NET_RAW,
# which open their raw sockets, and has systemd read the units that come
# with avb-endpointd: its own, and the link units it runs as host entities
# need them, keeping EEE and PAUSE off the link, and makes the gptpd group
# gptpd@ runs in, as gptpd's own package did. Says what installing changes
# on the system and why.
# Stops the ptp4l units older releases started, as gptpd keeps the
# network's time now, and on Debian removes their unchanged
# configurations (see preinstall.sh), then says when no interface can
# carry host entities.
if [ -n "${DPKG_MAINTSCRIPT_PACKAGE:-}" ]; then
    for config in ptp4l-gptp.cfg ptp4l-lite.cfg; do
        dpkg-maintscript-helper rm_conffile "/etc/triib/$config" 1.3.0-1~ -- "$@" || exit 1
    done
    rmdir /etc/triib 2>/dev/null || true
fi
for program in /usr/lib/triib/triib-netraw /usr/lib/avb-endpointd/avb-netraw; do
    if ! setcap cap_net_raw+ep "$program"; then
        echo "triib: could not grant $program CAP_NET_RAW; run: sudo setcap cap_net_raw+ep $program" >&2
    fi
done
# systemd-sysusers where there is one, as on any desktop; groupadd where
# not, as in a container.
if command -v systemd-sysusers >/dev/null 2>&1; then
    systemd-sysusers gptpd.conf || true
fi
if ! getent group gptpd >/dev/null 2>&1; then
    groupadd --system gptpd || echo "triib: could not make the gptpd group; run: sudo groupadd --system gptpd" >&2
fi
cat <<'EOF'
triib: to reach AVB and Milan devices, and to run this computer's own
entities, this package
  - gives /usr/lib/triib/triib-netraw and
    /usr/lib/avb-endpointd/avb-netraw CAP_NET_RAW, so only those small
    helpers open raw network sockets, and triib, triib-cli and
    avb-endpointd run without root;
  - installs avb-endpointd@.service, a user service that runs this
    computer's entities on an interface once you add one in triib, and
    at each desktop login after, with or without triib open;
  - relies on RealtimeKit (rtkit), as PipeWire does, to run host
    entities' stream threads at realtime priority, so a busy computer
    doesn't hold up their audio;
  - installs avb-link@.service, avb-link-reset@.service and a polkit
    rule that lets you run them. When a host entity starts on an
    interface, avb-link@ keeps its frames on one transmit queue, with
    room for about 130 microseconds of the link's traffic, under
    fq_codel, which sends frames in the order they come. It turns
    Energy-Efficient Ethernet and PAUSE off, reconnecting the link once
    if they were on. avb-link-reset@ reconnects a link whose driver
    leaves PTP time stamps on received frames;
  - installs gptpd, which keeps the network's time for host entities,
    with gptpd@.service, a gptpd group whose members may send it
    commands, and a polkit rule that lets you start it on an interface.
Nothing on an interface changes until a host entity starts there.
EOF
if [ -d /run/systemd/system ]; then
    systemctl daemon-reload || true
    # Started, never enabled, so one runs until stopped or a reboot.
    systemctl stop 'triib-ptp4l-gptp@*.service' 'triib-ptp4l-lite@*.service' 2>/dev/null || true
fi
/usr/lib/triib/endpoint-check || true
exit 0
