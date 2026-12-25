# shellcheck shell=bash
SKIPUNZIP=1

# Samsung Weather (com.sec.android.daemonapp) is a preload app and must come from
# the same firmware family as the rest of the system image. With the Android 13
# build (1.6.60.41, targetSdk 33) the app never got past its location lookup on
# this Android 17 framework: it sat on "正在搜索…" forever, the home screen widget
# asked to be tapped to fetch weather, even though LocationManager already had a
# valid fix (network/wifi, CLocationService).
#
# The SM-S9280 CHC Android 17 donor (the system side of this ROM) ships
# SamsungWeather 1.7.30.70 (targetSdk 37) in /system/preload, so use that one.
# The Android 13 package (N9860ZCUDHZE1) is kept only as a fallback.
#
# Installing the Android 17 package over the running Android 13 one with
# `adb install` is refused (-3001 INSTALL_FAILED_REJECTED_BY_BUILDTYPE), so this
# swap can only be validated through a build.
#
# Override WEATHER_APK when the file lives elsewhere.
# Copied out of the donor to an ASCII path so the build script never has to
# quote a Chinese directory name.
#   source: /Volumes/ROMWork/其他机型/S9280/CHC_应用解包_20261224/
#           apk/system/system/preload/SamsungWeather/SamsungWeather.apk
#   md5:    9b6b1328ad740f94cd4289d4d44b1e02
WEATHER_APK="${WEATHER_APK:-/media/psf/ROMWork/c2q/152_S9280A17_weather_20261225/SamsungWeather.apk}"
WEATHER_APK_A13="${WEATHER_APK_A13:-/media/psf/ROMWork/c2q/134_N9860CHC_A13_20261225/SamsungWeather.apk}"

if [ ! -f "$WEATHER_APK" ] && [ -f "$WEATHER_APK_A13" ]; then
    LOGE "Android 17 Samsung Weather not found: $WEATHER_APK"
    LOG "- Falling back to the Android 13 package"
    WEATHER_APK="$WEATHER_APK_A13"
fi

if [ ! -f "$WEATHER_APK" ]; then
    ABORT "Samsung Weather apk not found: $WEATHER_APK. The widget and the leftmost page depend on it, so a missing apk is a hard error instead of a silent skip"
else
    LOG "- Adding Samsung Weather to preload apps: $(basename "$(dirname "$WEATHER_APK")")"
    WEATHER_PRELOAD_PATH="system/preload/SamsungWeather/com.sec.android.daemonapp==/base.apk"
    mkdir -p "$WORK_DIR/system/$(dirname "$WEATHER_PRELOAD_PATH")"
    cp -a "$WEATHER_APK" "$WORK_DIR/system/$WEATHER_PRELOAD_PATH" || return 1

    WEATHER_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    if [ -f "$WEATHER_ALLOWED_XML" ] && ! grep -q "com.sec.android.daemonapp" "$WEATHER_ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"com.sec.android.daemonapp\"/>\n</config>|" "$WEATHER_ALLOWED_XML"
    fi
    unset WEATHER_PRELOAD_PATH WEATHER_ALLOWED_XML
fi
unset WEATHER_APK WEATHER_APK_A13
