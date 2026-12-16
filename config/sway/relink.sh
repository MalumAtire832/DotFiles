#!/bin/sh
# Bring the side monitors back to 2560x1440 when their DisplayPort link has
# come up slow.
#
# Sometimes a link trains at reduced bandwidth, and the kernel then drops
# every mode the link cannot carry: the monitor is stuck at 2048x1152 or
# 1920x1080, and `output ... mode` cannot force 2560x1440, because the mode
# is no longer offered. Running it at a lower refresh rate to fit the slow
# link is no way round it either: the panels reject anything much under 60Hz
# with "OUT OF RANGE". The cure is to make the link retrain. This tries the
# gentle way first (disable and re-enable the output in sway), and then the
# forceful one (a simulated hotplug through amdgpu's debugfs, which needs
# sudo). An output that already offers the full mode is left alone.
#
# usage: relink.sh [left|right...]   (default: both)
#
# left and right map to $monitor_left and $monitor_right from the sway
# config; rename an output there and it must be renamed here too.

set -eu

want=2560x1440
rate=60Hz

[ $# -gt 0 ] || set -- left right

# Translate each side into its output name, in place.
for side in "$@"; do
    case "$side" in
        left)  out=DP-2 ;;
        right) out=DP-1 ;;
        *) echo "usage: ${0##*/} [left|right...]" >&2; exit 2 ;;
    esac
    shift
    set -- "$@" "$out"
done

# The first line of the connector's modes file is the best mode the kernel
# currently offers.
offers_full_mode() {
    head -n 1 /sys/class/drm/card*-"$1"/modes 2>/dev/null | grep -qx "$want"
}

status=0
for out in "$@"; do
    if ! ls -d /sys/class/drm/card*-"$out" >/dev/null 2>&1; then
        echo "$out: no such connector" >&2
        status=1
        continue
    fi

    if offers_full_mode "$out"; then
        echo "$out: link is fine"
    else
        echo "$out: $want not offered, re-enabling the output"
        swaymsg output "$out" disable
        sleep 2
        swaymsg output "$out" enable
        sleep 3
    fi

    if ! offers_full_mode "$out"; then
        echo "$out: still slow, forcing a hotplug (needs sudo)"
        # debugfs names the GPU by PCI address, not by card number.
        pci=$(basename "$(readlink -f /sys/class/drm/card*-"$out"/device/device)")
        # A connect event alone can leave the reduced mode list intact.
        # Reconnect on shell exit even if the wait is interrupted.
        sudo sh -eu -c '
            hotplug=$1
            reconnect() { echo 1 > "$hotplug"; }
            trap reconnect EXIT
            echo 0 > "$1"
            sleep 3
        ' sh "/sys/kernel/debug/dri/$pci/$out/trigger_hotplug"
        sleep 4
    fi

    if offers_full_mode "$out"; then
        swaymsg output "$out" mode "$want@$rate"
        echo "$out: set to $want@$rate"
    else
        echo "$out: still no $want; try turning the monitor off and on" >&2
        status=1
    fi
done

exit $status
