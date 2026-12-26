# shellcheck shell=bash
SKIPUNZIP=1

# Bixby refuses to run on this port with VOICE_SERVICE_OFF_BY_MODEL, i.e. the
# service answers "this model has no voice service". Patching the model string
# inside Bixby.apk is not enough: the 2026-12-22 experiment that did pass the
# whitelist changed the whole identity of the bixby.agent process
# (Build.MODEL + Build.DEVICE + Build.PRODUCT + SystemProperties.get) and the
# request header became x-device-model-name: SM-S9280, answering
# API.BXB_0000.200 instead of "Blocked by / White list: false".
#
# That is a per-process spoof, so it is shipped as DeviceSpoof (native Zygisk
# module + config app, both by XqFeng, validated on device 2026-12-22) instead
# of another global property rewrite: the rest of the system must keep
# reporting SM-N9860.
#
# The three payloads are preloaded, not activated: the config app is installed
# as usual, the two module zips sit next to it so they can be installed from
# BakaSU without copying anything over, because module activation lives in
# /data/adb/modules and cannot be written by a system image.
#
# Override BIXBY_SPOOF_DIR when the payloads live somewhere else.
BIXBY_SPOOF_DIR="${BIXBY_SPOOF_DIR:-/media/psf/ROMWork/c2q/140_DeviceSpoof内置_20261226}"

SPOOF_PKG="com.xqfeng.devicespoof"
SPOOF_PRELOAD="system/preload/DeviceSpoof"
SPOOF_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"

for SPOOF_FILE in DeviceSpoof.apk devicespoof-module-1.1.zip Zygisk-Next-1.5.3.zip; do
    if [ ! -f "$BIXBY_SPOOF_DIR/$SPOOF_FILE" ]; then
        ABORT "DeviceSpoof payload not found: $BIXBY_SPOOF_DIR/$SPOOF_FILE. Bixby stays unusable without it, so this is a hard error"
    fi
done

LOG "- Adding DeviceSpoof to preload apps"
mkdir -p "$WORK_DIR/system/$SPOOF_PRELOAD/$SPOOF_PKG==" || return 1
cp -f "$BIXBY_SPOOF_DIR/DeviceSpoof.apk" \
    "$WORK_DIR/system/$SPOOF_PRELOAD/$SPOOF_PKG==/base.apk" || return 1

LOG "- Adding the DeviceSpoof and Zygisk Next module packages next to it"
mkdir -p "$WORK_DIR/system/$SPOOF_PRELOAD/ksu" || return 1
cp -f "$BIXBY_SPOOF_DIR/devicespoof-module-1.1.zip" \
    "$WORK_DIR/system/$SPOOF_PRELOAD/ksu/devicespoof-module-1.1.zip" || return 1
cp -f "$BIXBY_SPOOF_DIR/Zygisk-Next-1.5.3.zip" \
    "$WORK_DIR/system/$SPOOF_PRELOAD/ksu/Zygisk-Next-1.5.3.zip" || return 1

if [ -f "$SPOOF_ALLOWED_XML" ] && ! grep -q "package=\"$SPOOF_PKG\"" "$SPOOF_ALLOWED_XML"; then
    sed -i "s|</config>|\t<allowed-system-preload package=\"$SPOOF_PKG\"/>\n</config>|" \
        "$SPOOF_ALLOWED_XML" || return 1
fi

unset BIXBY_SPOOF_DIR SPOOF_PKG SPOOF_PRELOAD SPOOF_ALLOWED_XML SPOOF_FILE
