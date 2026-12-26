# shellcheck shell=bash
SKIPUNZIP=1

# framework-res declares the 3 button bar as the base configuration
# (config_navBarInteractionMode=0). Gesture mode therefore only exists while a
# NavigationBarModeGestural RRO is enabled, which is not the case after a data
# wipe: the device comes up with 3 button until something enables that overlay.
#
# Only the interaction mode is flipped here. An earlier revision of this module
# also rewrote navigation_bar_height / _height_landscape / _width /
# _gesture_height, config_backGestureInset and the config_navBar* booleans, and
# restored the 48dp values inside the NavigationBarMode3Button RRO. On the
# device that produced a 1080x126 navbar surface in both modes which draws a
# single back chevron at the left edge and no home/recents buttons or gesture
# handle at all: the stock Samsung layout expects its stock dimens to stay in
# place next to the RRO that is meant to be active. Keep Samsung's numbers,
# change only the mode.
#
# Revert by deleting this module.

NAV_SET()
{
    local FILE_PATH="$1"
    local TAG="$2"
    local NAME="$3"
    local VALUE="$4"

    mkdir -p "$(dirname "$FILE_PATH")"
    if [ ! -f "$FILE_PATH" ]; then
        printf '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n</resources>\n' > "$FILE_PATH"
    fi

    sed -i "/<$TAG name=\"$NAME\">/d" "$FILE_PATH"
    sed -i "s|</resources>|    <$TAG name=\"$NAME\">$VALUE</$TAG>\n</resources>|" "$FILE_PATH"
}

LOG "- Setting gesture navigation as the framework default mode"
DECODE_APK "system" "system/framework/framework-res.apk"

FRAMEWORK_VALUES="$APKTOOL_DIR/system/framework/framework-res.apk/res/values"

NAV_SET "$FRAMEWORK_VALUES/integers.xml" integer config_navBarInteractionMode 2

unset NAV_SET FRAMEWORK_VALUES
