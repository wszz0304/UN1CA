# shellcheck shell=bash
SKIPUNZIP=1

# The CHC donor only carries SmartManagerCN (com.samsung.android.sm_cn, the
# mainland Smart Manager backed by sm.devicesecurity.tcm). Two packages the
# Settings app in this ROM still asks for are missing: SecSettings.apk imports
# "com.samsung.android.sm.devicesecurity", "com.samsung.android.sm.devicesecurity.tcm",
# "com.samsung.android.sm_cn" and "com.samsung.android.lool". The first and the
# last one only exist in the TGY dumps, so the
# "Security and privacy -> Device security" (安全管理) entry stays hidden while
# sales_code is TGY.
#
# Ship both TGY packages next to the CHC ones. All application ids are distinct,
# so nothing collides, and no sales code has to be faked. The matching
# permission files come along: without them the platform refuses to grant the
# signature|privileged permissions the two apps request.
#
# The donor has to match the framework generation of this ROM. The N9860 TGY
# dump only carries the Android 13 build of com.samsung.android.lool
# (13.6.05.4, targetSdk 33); on this Android 17 framework it dies as soon as the
# Device care screen is opened:
#   SecurityException: com.samsung.android.lool: One of RECEIVER_EXPORTED or
#   RECEIVER_NOT_EXPORTED should be specified ... StorageCategoryLiveData
# The SM-S9280 TGY dump carries the Android 17 build of the same package, so it
# is the preferred source and the N9860 dump is only a fallback.
SM_DONORS="SM-S9280_TGY SM-N9860_TGY"
SM_PKGS="priv-app/SmartManager_v5 app/SmartManager_v6_DeviceSecurity priv-app/SmartManager_v6_DeviceSecurity"
SM_PERM_PATTERNS="*com.samsung.android.lool.xml *com.samsung.android.sm.devicesecurity*.xml"

SM_FW_SRC=""
for SM_DONOR in $SM_DONORS; do
    if [ -f "$FW_DIR/$SM_DONOR/system/system/priv-app/SmartManager_v5/SmartManager_v5.apk" ]; then
        SM_FW_SRC="$FW_DIR/$SM_DONOR/system/system"
        SM_FW_NAME="$SM_DONOR"
        LOG "- Using $SM_DONOR as the SmartManager donor"
        break
    fi
done
if [ -z "$SM_FW_SRC" ]; then
    LOGE "No TGY dump with SmartManager_v5, skipping"
    return 0
fi

for SM_PKG in $SM_PKGS; do
    SM_APK_NAME="${SM_PKG##*/}"
    SM_SRC="$SM_FW_SRC/$SM_PKG/$SM_APK_NAME.apk"
    SM_DEST="$WORK_DIR/system/system/$SM_PKG/$SM_APK_NAME.apk"

    if [ ! -f "$SM_SRC" ]; then
        continue
    fi
    if [ -f "$SM_DEST" ]; then
        LOG "- Replacing $SM_APK_NAME with the $SM_FW_NAME build"
    else
        LOG "- Adding $SM_APK_NAME ($SM_FW_NAME)"
    fi

    mkdir -p "${SM_DEST%/*}" || return 1
    cp -a "$SM_SRC" "$SM_DEST" || return 1
    SET_METADATA "system" "system/$SM_PKG" 0 0 755 "u:object_r:system_file:s0" || return 1
    SET_METADATA "system" "system/$SM_PKG/$SM_APK_NAME.apk" 0 0 644 "u:object_r:system_file:s0" || return 1
done
unset SM_PKG SM_APK_NAME SM_SRC SM_DEST SM_DONOR

for SM_PATTERN in $SM_PERM_PATTERNS; do
    for SM_PERM_SRC in "$SM_FW_SRC"/etc/permissions/$SM_PATTERN; do
        [ -f "$SM_PERM_SRC" ] || continue
        SM_PERM="${SM_PERM_SRC##*/}"
        SM_PERM_DEST="$WORK_DIR/system/system/etc/permissions/$SM_PERM"

        if [ -f "$SM_PERM_DEST" ]; then
            continue
        fi

        LOG "- Adding $SM_PERM"
        mkdir -p "${SM_PERM_DEST%/*}" || return 1
        cp -a "$SM_PERM_SRC" "$SM_PERM_DEST" || return 1
        SET_METADATA "system" "system/etc/permissions/$SM_PERM" 0 0 644 "u:object_r:system_file:s0" || return 1
    done
done
unset SM_PATTERN SM_PERM_SRC SM_PERM SM_PERM_DEST

unset SM_FW_SRC SM_FW_NAME SM_DONORS SM_PKGS SM_PERM_PATTERNS
