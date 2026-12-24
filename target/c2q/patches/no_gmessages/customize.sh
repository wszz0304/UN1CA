# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: 信息应用统一用三星 Messages（system/app/Messages），
# 把 source 固件带来的 Google Messages（/product/priv-app/Messages）从包里删掉，
# 免得两个短信应用抢 android.app.role.SMS 默认角色。
LOG "- Removing Google Messages (/product/priv-app/Messages)"
DELETE_FROM_WORK_DIR "product" "priv-app/Messages" || return 1
