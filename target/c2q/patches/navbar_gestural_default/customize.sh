# shellcheck shell=bash
SKIPUNZIP=1

# framework-res still declares the 3 button bar as the base configuration
# (config_navBarInteractionMode=0, navigation_bar_height=48dp), and gesture mode
# only exists while the NavigationBarModeGestural RRO is enabled. Two things go
# wrong on this port because of that:
#
#   * every data wipe lands on 3 button until something enables the gestural
#     RRO, which is why the setup wizard shows 3 button as the choice, and
#   * if both NavigationBarModeGestural and NavigationBarMode3Button are enabled
#     at once, the bar is laid out from navigation_bar_frame_height (48dp/126px,
#     the value both RROs carry) while window insets come from
#     navigation_bar_height (15dp/39px from the gestural RRO), so the buttons
#     are drawn 87px into the content they are supposed to reserve space for.
#
# Make the gestural values the framework base, and give the 3 button RRO the
# resources it used to inherit from the base, so switching to buttons later stays
# correct instead of inheriting the 15dp gesture heights.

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

LOG "- Setting gesture navigation as the framework base"
DECODE_APK "system" "system/framework/framework-res.apk"

FRAMEWORK_VALUES="$APKTOOL_DIR/system/framework/framework-res.apk/res/values"

NAV_SET "$FRAMEWORK_VALUES/integers.xml" integer config_navBarInteractionMode 2
NAV_SET "$FRAMEWORK_VALUES/integers.xml" integer config_navBarOpacityMode 2
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_height 15.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_height_landscape 15.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_width 15.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_gesture_height 32.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen config_backGestureInset 30.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_frame_height 48.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_frame_height_landscape 48.0dp
NAV_SET "$FRAMEWORK_VALUES/dimens.xml" dimen navigation_bar_frame_width 48.0dp
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_allowSeamlessRotationDespiteNavBarMoving true
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_attachNavBarToAppDuringTransition true
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_imeDrawsImeNavBar true
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_navBarAlwaysShowOnSideEdgeGesture true
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_navBarCanMove false
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_navBarNeedsScrim false
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_navBarTapThrough true
NAV_SET "$FRAMEWORK_VALUES/bools.xml" bool config_showNavigationBar true

LOG "- Restoring the 3 button resources in NavigationBarMode3Button"
DECODE_APK "product" "overlay/NavigationBarMode3Button/NavigationBarMode3ButtonOverlay.apk"

BUTTON_VALUES="$APKTOOL_DIR/product/overlay/NavigationBarMode3Button/NavigationBarMode3ButtonOverlay.apk/res/values"

NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_height 48.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_height_landscape 48.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_width 48.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen config_backGestureInset 0.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_frame_height 48.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_frame_height_landscape 48.0dp
NAV_SET "$BUTTON_VALUES/dimens.xml" dimen navigation_bar_frame_width 48.0dp
NAV_SET "$BUTTON_VALUES/integers.xml" integer config_navBarOpacityMode 0
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_allowSeamlessRotationDespiteNavBarMoving false
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_attachNavBarToAppDuringTransition false
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_imeDrawsImeNavBar false
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_navBarAlwaysShowOnSideEdgeGesture false
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_navBarCanMove true
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_navBarNeedsScrim true
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_navBarTapThrough false
NAV_SET "$BUTTON_VALUES/bools.xml" bool config_showNavigationBar false

unset NAV_SET FRAMEWORK_VALUES BUTTON_VALUES
