#!/bin/sh

# Galaxy S4 (jfltexx)
# Delay PulseAudio initialization until the Android modem
# infrastructure has been running consistently.

GETPROP=/system/bin/getprop
QMUX_SOCKET=/dev/socket/qmux_audio/qmux_connect_socket

MAX_WAIT=90
STABLE_REQUIRED=10

elapsed=0
stable=0

echo "jfltexx-audio: waiting for modem services"

while [ "$elapsed" -lt "$MAX_WAIT" ]; do
    qmux=$("$GETPROP" init.svc.qmuxd 2>/dev/null)
    ril=$("$GETPROP" init.svc.ril-daemon 2>/dev/null)

    if [ "$qmux" = running ] &&
       [ "$ril" = running ] &&
       [ -S "$QMUX_SOCKET" ]; then
        stable=$((stable + 1))
    else
        stable=0
    fi

    if [ "$stable" -ge "$STABLE_REQUIRED" ]; then
        echo "jfltexx-audio: modem services ready after ${elapsed}s"
        exit 0
    fi

    sleep 1
    elapsed=$((elapsed + 1))
done

echo "jfltexx-audio: WARNING - modem readiness timeout" >&2

# Don't permanently prevent PulseAudio from starting.
exit 0