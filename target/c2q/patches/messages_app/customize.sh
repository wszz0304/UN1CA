# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: ROM 里把 com.samsung.android.messaging 精简掉了，只剩 Google Messages。
# 该 APK 无法用 adb 侧装：三星 user 版构建会返回 -3001 INSTALL_FAILED_REJECTED_BY_BUILDTYPE
# 只能作为系统预置应用打进 system 镜像。
LOG "- Adding Samsung Messages 16.4.00.99 to /system/app"
if [ -f "$MODPATH/system/app/Messages/Messages.apk" ]; then
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/app/Messages/Messages.apk" 0 0 644 "u:object_r:system_file:s0" || return 1
else
    LOGW "- Messages.apk missing in $MODPATH"
fi
