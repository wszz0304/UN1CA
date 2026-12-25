# shellcheck shell=bash
SKIPUNZIP=1

# Samsung Notes (com.samsung.android.app.notes) is not part of the CHC donor and
# was installed from the store on the reference device. Ship the pulled base.apk
# through the preload mechanism, so the app stays uninstallable but keeps getting
# store updates. Override NOTES_APK when the file lives elsewhere.
NOTES_APK="${NOTES_APK:-/media/psf/ROMWork/c2q/133_国行精简与集成_20261225/apk/SamsungNotes-4.4.45.37.apk}"

if [ ! -f "$NOTES_APK" ]; then
    ABORT "Samsung Notes apk not found: $NOTES_APK. Notes is preinstalled on purpose, so a missing apk is a hard error instead of a silent skip"
else
    LOG "- Adding Samsung Notes to preload apps"
    NOTES_PRELOAD_PATH="system/preload/SamsungNotes/com.samsung.android.app.notes==/base.apk"
    mkdir -p "$WORK_DIR/system/$(dirname "$NOTES_PRELOAD_PATH")"
    cp -a "$NOTES_APK" "$WORK_DIR/system/$NOTES_PRELOAD_PATH" || return 1

    NOTES_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    if [ -f "$NOTES_ALLOWED_XML" ] && ! grep -q "com.samsung.android.app.notes" "$NOTES_ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"com.samsung.android.app.notes\"/>\n</config>|" "$NOTES_ALLOWED_XML"
    fi
    unset NOTES_PRELOAD_PATH NOTES_ALLOWED_XML
fi
unset NOTES_APK
