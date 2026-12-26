#!/system/bin/sh
# One shot: the CHC keyboard has to be enabled and selected once. Doing it every
# boot would override a user who picks another keyboard later.
MARKER="/data/misc/sogou_ime_default.applied"

if [ -f "$MARKER" ]; then
    exit 0
fi

# Let the input method manager settle before touching it.
sleep 5

IME="com.sohu.inputmethod.sogou.samsung/.SogouIME"

# ime enable appends to enabled_input_methods without dropping the other
# keyboards, then ime set makes it the default. Both go through the input
# method service so subtypes stay consistent.
ime enable "$IME" 2>/dev/null
ime set "$IME" 2>/dev/null
sleep 2

WANTED="com.sohu.inputmethod.sogou.samsung"
CURRENT="$(settings get secure default_input_method 2>/dev/null)"
case "$CURRENT" in
    "$WANTED"/*)
        echo "default_input_method already $CURRENT" > "$MARKER"
        exit 0
        ;;
esac

# Fallback for a build where the ime command is refused in the init domain.
settings put secure enabled_input_methods \
    "com.sohu.inputmethod.sogou.samsung/.SogouIME:com.samsung.android.honeyboard/.service.HoneyBoardService"
settings put secure default_input_method "com.sohu.inputmethod.sogou.samsung/.SogouIME"
echo "default_input_method ${CURRENT} -> sogou" > "$MARKER"
