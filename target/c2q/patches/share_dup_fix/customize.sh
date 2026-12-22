# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-22: 分享面板去重。
# 面板里并排两个「快速分享」= 三星 ShareLive + Google(GMS) Nearby Sharing。
# OneUI 9 已把三星快速分享迁移到 Google 快速分享，所以保留 GMS 那个、禁用三星的分享入口。
# 反向（禁用 GMS 那个）做不到：GMS 持有 CHANGE_COMPONENT_ENABLED_STATE，
# pm disable 后 0.5 秒内被它自己重新启用（logcat callingPackage=com.google.android.gms）。
LOG "- Installing share sheet dedupe (disable Samsung ShareLive share target)"
ADD_TO_WORK_DIR "$MODPATH" "system" "system/bin/xqfeng_share_dup_fix.sh" 0 0 755 "u:object_r:system_file:s0"

# 开机自动执行：走 KernelSU 的 /data/adb/service.d（u:r:ksu:s0）。
# 放在 /system/etc/init/*.rc 里的独立 rc 在 Samsung init 上不会被注册（实测 init.svc 为空），
# 直接写进 init.rc 又要处理 SELinux 域，service.d 是最干净的路径。
if [ -d "/data/adb" ]; then
    mkdir -p /data/adb/service.d 2>/dev/null
    if cp "$MODPATH/system/bin/xqfeng_share_dup_fix.sh" /data/adb/service.d/10_xqfeng_share_dup.sh 2>/dev/null; then
        chmod 0755 /data/adb/service.d/10_xqfeng_share_dup.sh
        LOG "- Installed KSU service.d hook: /data/adb/service.d/10_xqfeng_share_dup.sh"
    else
        LOG "- WARN: /data/adb/service.d not writable, boot hook skipped"
    fi
fi

unset MODPATH
