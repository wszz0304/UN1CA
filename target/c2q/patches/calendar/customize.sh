# shellcheck shell=bash
SKIPUNZIP=1

# The SM-N9860 CHC Android 13 firmware (N9860ZCUDHZE1) ships Samsung Calendar
# (com.samsung.android.calendar 12.4.07.15, target SDK 33) and the Google
# calendar sync adapter in /system/preload. Neither S9280 CHC nor the TARGET
# N9860 TGY donor carries the calendar *app*, only the provider
# (com.android.providers.calendar, Samsung 12.8.00.7), so the One UI leftmost
# page offers its calendar widget as a "quick download" that answers
# "not supported" - there is simply no activity behind it.
# Both apps go through the preload mechanism so they stay uninstallable and
# updatable. Override CALENDAR_DIR when the files live somewhere else.
CALENDAR_DIR="${CALENDAR_DIR:-/media/psf/ROMWork/c2q/138_日历组件_20261225}"

CALENDAR_PRELOAD_APPS="
SamsungCalendar/com.samsung.android.calendar==/base.apk:SamsungCalendar.apk
GoogleCalendarSyncAdapter/com.google.android.syncadapters.calendar==/base.apk:GoogleCalendarSyncAdapter.apk
"

CALENDAR_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"

while IFS=: read -r CALENDAR_PATH CALENDAR_FILE; do
    [ -n "$CALENDAR_PATH" ] || continue

    if [ ! -f "$CALENDAR_DIR/$CALENDAR_FILE" ]; then
        ABORT "Calendar apk not found: $CALENDAR_DIR/$CALENDAR_FILE. The leftmost page offers the calendar widget, so a missing apk is a hard error instead of a silent skip"
    fi

    LOG "- Adding $CALENDAR_FILE to preload apps"
    mkdir -p "$WORK_DIR/system/system/preload/$(dirname "$CALENDAR_PATH")"
    cp -a "$CALENDAR_DIR/$CALENDAR_FILE" "$WORK_DIR/system/system/preload/$CALENDAR_PATH" || return 1

    CALENDAR_PKG="${CALENDAR_PATH%%==*}"
    CALENDAR_PKG="${CALENDAR_PKG#*/}"
    if [ -f "$CALENDAR_ALLOWED_XML" ] && ! grep -q "package=\"$CALENDAR_PKG\"" "$CALENDAR_ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"$CALENDAR_PKG\"/>\n</config>|" "$CALENDAR_ALLOWED_XML" || return 1
    fi
done <<< "$CALENDAR_PRELOAD_APPS"

unset CALENDAR_DIR CALENDAR_PRELOAD_APPS CALENDAR_ALLOWED_XML CALENDAR_PATH CALENDAR_FILE CALENDAR_PKG
