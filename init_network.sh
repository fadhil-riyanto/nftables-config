#!/bin/sh
set -e;
set -x;

if [ $USE_VPN -eq 1 ]; then
    ip link show wg-fr001 &> /dev/null && \
    ip link del wg-fr001

    wg-quick up wg-fr001

    ip route del default
    ip route add 195.154.94.231 via wlan0
fi;


