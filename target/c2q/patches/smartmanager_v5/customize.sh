# shellcheck shell=bash
SKIPUNZIP=1

# The CHC donor only carries SmartManagerCN (com.samsung.android.sm_cn), the
# mainland Smart Manager backed by the Tencent engine (sm.devicesecurity.tcm).
# With sales_code=TGY the Settings entry "Security and privacy -> Device security"
# (安全管理) stays hidden because it is wired up through the TGY Smart Manager
# (com.samsung.android.sm). Pull that apk from the TARGET firmware, which is the
# N9860 Hong Kong donor already unpacked next to the SOURCE one, so the entry
# comes back without touching the sales code. Both packages have distinct
# application ids, so the CHC copy can stay in place as well.
SM_V5_SRC="$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/priv-app/SmartManager_v5"

if [ ! -f "$SM_V5_SRC/SmartManager_v5.apk" ]; then
    LOGE "SmartManager_v5.apk not found in TARGET firmware: $SM_V5_SRC, skipping"
else
    LOG "- Adding SmartManager_v5 (TGY) to /system/priv-app"
    mkdir -p "$WORK_DIR/system/system/priv-app/SmartManager_v5"
    cp -a "$SM_V5_SRC/SmartManager_v5.apk" \
        "$WORK_DIR/system/system/priv-app/SmartManager_v5/SmartManager_v5.apk" || return 1
    if [ -f "$SM_V5_SRC/SmartManager_v5.apk.prof" ]; then
        cp -a "$SM_V5_SRC/SmartManager_v5.apk.prof" \
            "$WORK_DIR/system/system/priv-app/SmartManager_v5/SmartManager_v5.apk.prof" || return 1
    fi
    SET_METADATA "system" "system/priv-app/SmartManager_v5" 0 0 755 "u:object_r:system_file:s0" || return 1
    SET_METADATA "system" "system/priv-app/SmartManager_v5/SmartManager_v5.apk" 0 0 644 "u:object_r:system_file:s0" || return 1
fi
unset SM_V5_SRC
