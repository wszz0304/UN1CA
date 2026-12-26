#!/system/bin/sh
# One shot: only touch the setting on a device that has never had it written by
# this script, otherwise a user who turns RAM Plus back on would see it reset on
# every boot.
MARKER="/data/misc/ramplus_off.applied"

if [ -f "$MARKER" ]; then
    exit 0
fi

CURRENT="$(settings get global ram_expand_size 2>/dev/null)"
# 0 is RAM Plus off; the value list Samsung offers is 2,4,6,8,12 GB.
settings put global ram_expand_size 0
echo "ram_expand_size ${CURRENT} -> 0" > "$MARKER"
