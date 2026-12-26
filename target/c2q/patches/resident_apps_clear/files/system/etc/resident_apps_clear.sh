#!/system/bin/sh
# One shot: clear the resident app list only while the key is still unset. A
# device that has already been through this boot keeps whatever the user chose.
MARKER="/data/misc/resident_apps_clear.applied"

if [ -f "$MARKER" ]; then
    exit 0
fi

# SmartManager needs a moment to come up before its key is readable.
sleep 5

CURRENT="$(settings get system ram.resident 2>/dev/null)"
case "$CURRENT" in
    null|"")
        settings put system ram.resident ""
        echo "ram.resident was unset -> empty" > "$MARKER"
        ;;
    *)
        echo "ram.resident already set to '$CURRENT', left alone" > "$MARKER"
        ;;
esac
