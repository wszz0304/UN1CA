#!/system/bin/sh
# One shot: clear the resident app list only while the key is still unset. A
# device that has already been through this boot keeps whatever the user chose.
if [ "$(getprop persist.xqfeng.resident_apps_clear)" = "1" ]; then
    exit 0
fi

# SmartManager needs a moment to come up before its key is readable.
sleep 5

CURRENT="$(settings get system ram.resident 2>/dev/null)"
case "$CURRENT" in
    null|"")
        settings put system ram.resident ""
        setprop persist.xqfeng.resident_apps_clear 1
        ;;
    *)
        setprop persist.xqfeng.resident_apps_clear 1
        ;;
esac
