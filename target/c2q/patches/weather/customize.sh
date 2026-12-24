# shellcheck shell=bash
SKIPUNZIP=1

# The SM-N9860 CHC Android 13 firmware (N9860ZCUDHZE1) is the only donor that
# ships Samsung Weather (com.sec.android.daemonapp, 1.6.60.41, target SDK 33).
# It sits in /system/preload there and is pulled out of the unpacked super image
# into the ROM-Work archive. Ship it through the preload mechanism so it stays
# uninstallable and updatable. Override WEATHER_APK when the file lives elsewhere.
WEATHER_APK="${WEATHER_APK:-/media/psf/ROMWork/c2q/134_N9860CHC_A13_20261225/SamsungWeather.apk}"

if [ ! -f "$WEATHER_APK" ]; then
    LOGE "Samsung Weather apk not found: $WEATHER_APK, skipping"
else
    LOG "- Adding Samsung Weather to preload apps"
    WEATHER_PRELOAD_PATH="system/preload/SamsungWeather/com.sec.android.daemonapp==/base.apk"
    mkdir -p "$WORK_DIR/system/$(dirname "$WEATHER_PRELOAD_PATH")"
    cp -a "$WEATHER_APK" "$WORK_DIR/system/$WEATHER_PRELOAD_PATH" || return 1

    WEATHER_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    if [ -f "$WEATHER_ALLOWED_XML" ] && ! grep -q "com.sec.android.daemonapp" "$WEATHER_ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"com.sec.android.daemonapp\"/>\n</config>|" "$WEATHER_ALLOWED_XML"
    fi
    unset WEATHER_PRELOAD_PATH WEATHER_ALLOWED_XML
fi
unset WEATHER_APK
