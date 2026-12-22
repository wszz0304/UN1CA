# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-22: 分享面板里两个「快速分享」= 三星 ShareLive + GMS Nearby Sharing。
# 只禁用 GMS 那个；sysconfig 的 disabled-components 只在首次扫描时生效，
# GMS 之后会自己把组件重新启用，所以再加一个开机补丁。
LOG "- Installing boot-time Google Quick Share blocker"
ADD_TO_WORK_DIR "$MODPATH" "system" "system/bin/xqfeng_disable_gmsshare.sh" 0 0 755 "u:object_r:system_file:s0"
ADD_TO_WORK_DIR "$MODPATH" "system" "system/etc/init/xqfeng_noshare.rc"     0 0 644 "u:object_r:system_file:s0"

unset MODPATH
