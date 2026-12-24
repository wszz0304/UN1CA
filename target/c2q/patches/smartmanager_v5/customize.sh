# shellcheck shell=bash
SKIPUNZIP=1

# The CHC donor only carries SmartManagerCN (com.samsung.android.sm_cn, the
# mainland Smart Manager backed by sm.devicesecurity.tcm). Two packages the
# Settings app in this ROM still asks for are missing: SecSettings.apk imports
# "com.samsung.android.sm.devicesecurity", "com.samsung.android.sm.devicesecurity.tcm",
# "com.samsung.android.sm_cn" and "com.samsung.android.lool". The first and the
# last one only exist in the N9860 Hong Kong donor, so the
# "Security and privacy -> Device security" (安全管理) entry stays hidden while
# sales_code is TGY.
#
# Ship both TGY packages next to the CHC ones. All application ids are distinct,
# so nothing collides, and no sales code has to be faked. The matching
# privapp-permissions files come along: without them the platform refuses to
# grant the signature|privileged permissions the two apps request.
#
# TARGET_FIRMWARE_PATH is only set inside create_work_dir.sh and is not exported
# to the module environment, so derive the donor directory here.
SM_FW_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
SM_FW_SRC="$FW_DIR/$SM_FW_PATH/system/system"

# Paths relative to system/system in the TARGET firmware.
SM_APPS="
priv-app/SmartManager_v5/SmartManager_v5.apk
priv-app/SmartManager_v6_DeviceSecurity/SmartManager_v6_DeviceSecurity.apk
"
SM_PERM_FILES="
privapp-permissions-com.samsung.android.lool.xml
privapp-permissions-com.samsung.android.sm.devicesecurity_v6.xml
"

for SM_APK in $SM_APPS; do
    if [ ! -f "$SM_FW_SRC/$SM_APK" ]; then
        LOGE "$SM_APK not found in TARGET firmware, skipping"
        continue
    fi

    LOG "- Adding $(basename "$SM_APK") (TGY)"
    mkdir -p "$WORK_DIR/system/system/${SM_APK%/*}"
    cp -a "$SM_FW_SRC/$SM_APK" "$WORK_DIR/system/system/$SM_APK" || return 1
    SET_METADATA "system" "system/${SM_APK%/*}" 0 0 755 "u:object_r:system_file:s0" || return 1
    SET_METADATA "system" "system/$SM_APK" 0 0 644 "u:object_r:system_file:s0" || return 1
done
unset SM_APK

for SM_PERM in $SM_PERM_FILES; do
    SM_PERM_SRC="$SM_FW_SRC/etc/permissions/$SM_PERM"
    SM_PERM_DEST="$WORK_DIR/system/system/etc/permissions/$SM_PERM"

    if [ -f "$SM_PERM_DEST" ] || [ ! -f "$SM_PERM_SRC" ]; then
        continue
    fi

    LOG "- Adding $SM_PERM (TGY)"
    mkdir -p "${SM_PERM_DEST%/*}"
    cp -a "$SM_PERM_SRC" "$SM_PERM_DEST" || return 1
    SET_METADATA "system" "system/etc/permissions/$SM_PERM" 0 0 644 "u:object_r:system_file:s0" || return 1
done
unset SM_PERM SM_PERM_SRC SM_PERM_DEST

unset SM_FW_SRC SM_FW_PATH SM_APPS SM_PERM_FILES
