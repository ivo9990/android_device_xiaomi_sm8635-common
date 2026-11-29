#!/vendor/bin/sh
#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# The keyboard cover driver (nanosic) registers the cover's HID devices
# (keyboard, mouse, touchpad, consumer keys) at boot whether or not a cover is
# attached, so Android always lists a "Xiaomi Keyboard" and notifies that it
# was configured. Keep those devices unbound from their HID drivers while the
# driver reports no cover, and bind them again once a cover is connected.

STATUS=/sys/devices/virtual/nanodev/nanodev0/_version176x
[ -r "$STATUS" ] || exit 0

set_bound() {
    for dev in /sys/bus/hid/devices/0006:15D9:00A[1-4].*; do
        [ -e "$dev" ] || continue
        id=${dev##*/}
        case "$id" in
            *:00A1.*) drv=/sys/bus/hid/drivers/hid-multitouch ;;
            *) drv=/sys/bus/hid/drivers/hid-generic ;;
        esac
        if [ "$1" = 1 ]; then
            [ -L "$drv/$id" ] || echo "$id" > "$drv/bind"
        else
            [ -L "$drv/$id" ] && echo "$id" > "$drv/unbind"
        fi
    done
}

while true; do
    read -r state < "$STATUS"
    case "$state" in
        *'Connected=[1]'*) set_bound 1 ;;
        *) set_bound 0 ;;
    esac
    sleep 2
done
