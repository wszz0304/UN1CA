#!/system/bin/sh
# Runs once the device has finished booting, then never again unless the user
# removes the module. init cannot write these keys itself: the settings CLI
# needs WRITE_SECURE_SETTINGS and the init domain does not carry it.
MODDIR=${0%/*}
FLAG=/data/adb/xqfeng_tweaks.applied
[ -f "$FLAG" ] && exit 0

# Wait for the settings provider to come up.
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 180 ]; do
    sleep 2
    i=$((i + 1))
done
[ "$(getprop sys.boot_completed)" = "1" ] || exit 0

settings put global ram_expand_size 0
settings put system ram.resident ""
touch "$FLAG"
