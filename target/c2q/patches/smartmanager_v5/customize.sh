# shellcheck shell=bash
SKIPUNZIP=1

# Device care and device security have to come from the same firmware as the
# system image they run on, and the two families name them differently:
#
#   SM-S9280 CHC (this ROM's system on main-Cn)
#     priv-app/SmartManagerCN/SmartManagerCN.apk
#       com.samsung.android.sm_cn                  18.0.02.8   targetSdk 37
#     app/SmartManager_v6_DeviceSecurity_CN/SmartManager_v6_DeviceSecurity_CN.apk
#       com.samsung.android.sm.devicesecurity.tcm  10.0.05     targetSdk 36
#
#   SM-S9280 TGY (main-Hk system)
#     priv-app/SmartManager_v5/SmartManager_v5.apk
#       com.samsung.android.lool                   Android 17 build
#     app/SmartManager_v6_DeviceSecurity/SmartManager_v6_DeviceSecurity.apk
#       com.samsung.android.sm.devicesecurity
#
#   SM-N9860 TGY (device base only, Android 13)
#     priv-app/SmartManager_v5/SmartManager_v5.apk
#       com.samsung.android.lool                   13.6.05.4  targetSdk 33
#
# Importing the TGY pair on top of a CHC system is what broke Device care: the
# Settings tile resolved to the imported com.samsung.android.lool, and that
# package dies on this Android 17 framework as soon as the screen opens:
#   SecurityException: com.samsung.android.lool: One of RECEIVER_EXPORTED or
#   RECEIVER_NOT_EXPORTED should be specified ... StorageCategoryLiveData
# The CHC pair the system already ships (com.samsung.android.sm_cn) is what a
# retail CHC device runs, so there is nothing to import.
#
# This module therefore only restores the pair that belongs to the system donor,
# matched by name, and never mixes the two families. On a CHC build it does
# nothing unless the packages were dropped; on a TGY build it restores the TGY
# ones (which that system already carries).
SM_FW_SRC=""

if [ -n "${SOURCE_FIRMWARE:-}" ]; then
    SM_SRC_PATH="$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"
    if [ -d "$FW_DIR/$SM_SRC_PATH/system/system" ]; then
        SM_FW_SRC="$FW_DIR/$SM_SRC_PATH/system/system"
    fi
fi

if [ -z "$SM_FW_SRC" ]; then
    LOGE "Cannot resolve the system firmware directory, leaving Device care untouched"
    return 0
fi

LOG "- Device care source: ${SM_FW_SRC#"$FW_DIR/"}"

# "<install dir relative to system/system>:<package id>", one entry per line.
SM_ENTRIES="
priv-app/SmartManagerCN:com.samsung.android.sm_cn
app/SmartManager_v6_DeviceSecurity_CN:com.samsung.android.sm.devicesecurity.tcm
priv-app/SmartManager_v5:com.samsung.android.lool
app/SmartManager_v6_DeviceSecurity:com.samsung.android.sm.devicesecurity
priv-app/SmartManager_v6_DeviceSecurity:com.samsung.android.sm.devicesecurity
"

while IFS=: read -r SM_PKG SM_ID; do
    [ -n "$SM_PKG" ] || continue

    SM_APK_NAME="${SM_PKG##*/}"
    SM_SRC="$SM_FW_SRC/$SM_PKG/$SM_APK_NAME.apk"
    SM_DEST="$WORK_DIR/system/system/$SM_PKG/$SM_APK_NAME.apk"

    # Only put back what this donor really carries and the work dir lost.
    if [ ! -f "$SM_SRC" ] || [ -f "$SM_DEST" ]; then
        continue
    fi

    LOG "- Restoring $SM_APK_NAME ($SM_ID) from the system donor"
    mkdir -p "${SM_DEST%/*}" || return 1
    cp -a "$SM_SRC" "$SM_DEST" || return 1
    SET_METADATA "system" "system/$SM_PKG" 0 0 755 "u:object_r:system_file:s0" || return 1
    SET_METADATA "system" "system/$SM_PKG/$SM_APK_NAME.apk" 0 0 644 "u:object_r:system_file:s0" || return 1

    for SM_PERM_KIND in privapp signature; do
        SM_PERM="$SM_PERM_KIND-permissions-$SM_ID.xml"
        SM_PERM_SRC="$SM_FW_SRC/etc/permissions/$SM_PERM"
        SM_PERM_DEST="$WORK_DIR/system/system/etc/permissions/$SM_PERM"

        if [ ! -f "$SM_PERM_SRC" ] || [ -f "$SM_PERM_DEST" ]; then
            continue
        fi

        LOG "- Restoring $SM_PERM"
        cp -a "$SM_PERM_SRC" "$SM_PERM_DEST" || return 1
        SET_METADATA "system" "system/etc/permissions/$SM_PERM" 0 0 644 "u:object_r:system_file:s0" || return 1
    done
done <<< "$SM_ENTRIES"

unset SM_ENTRIES SM_PKG SM_ID SM_APK_NAME SM_SRC SM_DEST SM_PERM SM_PERM_KIND SM_PERM_SRC SM_PERM_DEST SM_FW_SRC SM_SRC_PATH
