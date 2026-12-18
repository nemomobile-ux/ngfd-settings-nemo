#!/bin/bash
# Checks that every vibration effect of the events is listed and defined, and that they fit in the kernel driver.
cd "$(dirname "$0")/../data" || exit 1 #"
settings=plugins.d/50-ffmemless.ini
failed=0
supported=$(sed -n 's/^supported_effects *= *//p' $settings | tr ';' ' ')
used=$(sed -n 's/^haptic.effect *= *//p' events.d/*.ini | sort -u)
for effect in $used; do
    if [[ " $supported " != *" $effect "* ]]; then
        echo "FAIL: $effect is used by an event but not in supported_effects"
        failed=1
    fi
done
for effect in $supported; do
    if ! grep -q "^${effect}_TYPE" $settings; then
        echo "FAIL: $effect is in supported_effects but has no ${effect}_TYPE"
        failed=1
    fi
done
if [ "$(echo $supported | wc -w)" -ge 16 ]; then
    echo "FAIL: the kernel driver holds 16 effects for all programs"
    failed=1
fi
[ $failed = 0 ] && echo "PASS"
exit $failed
