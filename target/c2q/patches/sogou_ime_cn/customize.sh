# shellcheck shell=bash
SKIPUNZIP=1

# The port ships the global HoneyBoard, which has no Simplified Chinese
# prediction model and no Sogou integration. The CHC firmware pairs HoneyBoard
# with the carrier keyboard CustomizedSogouIME (com.sohu.inputmethod.sogou.samsung)
# and a Sogou prediction database. The database is already shipped by the
# keyboard_sipdb patch (/product/sipdb/SOGOUDB); what is missing is the keyboard
# itself, so it is taken from the CHC firmware and put on preload.
#
# The default input method cannot be changed from defaults.xml, so a one shot
# init service flips it on the first boot (see sogou_ime_default.rc).
#
# Override SOGOU_IME_SRC when the payload lives somewhere else.
SOGOU_IME_SRC="${SOGOU_IME_SRC:-$SRC_DIR/out/fw/SM-S9280_CHC/system/system/preload/CustomizedSogouIME/CustomizedSogouIME.apk}"

SOGOU_PKG="com.sohu.inputmethod.sogou.samsung"
SOGOU_PRELOAD="system/preload/CustomizedSogouIME"
SOGOU_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"

if [ ! -f "$SOGOU_IME_SRC" ]; then
    ABORT "CustomizedSogouIME.apk not found: $SOGOU_IME_SRC. Decode the CHC firmware into out/fw first, or set SOGOU_IME_SRC"
fi

LOG "- Adding CustomizedSogouIME ($SOGOU_PKG) to preload apps"
# Stock preload folders keep the apk flat (PhotoEditor_AIFull/PhotoEditor_AIFull.apk),
# so the payload keeps that shape instead of the pkg==/base.apk layout some
# Samsung preload dirs use.
mkdir -p "$WORK_DIR/system/$SOGOU_PRELOAD" || return 1
cp -f "$SOGOU_IME_SRC" "$WORK_DIR/system/$SOGOU_PRELOAD/CustomizedSogouIME.apk" || return 1
SET_METADATA "system" "$SOGOU_PRELOAD/CustomizedSogouIME.apk" 0 0 644 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "$SOGOU_PRELOAD" 0 0 755 "u:object_r:system_file:s0" || return 1

if [ ! -f "$SOGOU_ALLOWED_XML" ]; then
    ABORT "allowed-system-preload-apps.xml missing in WORK_DIR; preload apps would be rejected at boot"
fi

if ! grep -q "package=\"$SOGOU_PKG\"" "$SOGOU_ALLOWED_XML"; then
    LOG "- Allow-listing $SOGOU_PKG for system preload"
    sed -i "s|</config>|\t<allowed-system-preload package=\"$SOGOU_PKG\"/>\n</config>|" \
        "$SOGOU_ALLOWED_XML" || return 1
fi

LOG "- Adding the one-shot default input method service"
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/init/sogou_ime_default.rc" \
    0 0 644 "u:object_r:system_file:s0" || return 1
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/sogou_ime_default.sh" \
    0 0 755 "u:object_r:system_file:s0" || return 1

unset SOGOU_IME_SRC SOGOU_PKG SOGOU_PRELOAD SOGOU_ALLOWED_XML
