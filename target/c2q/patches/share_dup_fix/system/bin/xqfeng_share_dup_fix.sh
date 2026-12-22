#!/system/bin/sh
# XqFeng 2026-12-22: 分享面板去重（OneUI 9 / c2q）
#
# 现象：分享面板里并排出现两个「快速分享」。
#   1) 三星  com.samsung.android.app.sharelive/.presentation.main.MainActivity
#   2) Google com.google.android.gms/.nearby.sharing.main.MainActivity
#
# 为什么保留 Google 那个、禁用三星那个：
#   - OneUI 9 已经把三星快速分享迁移到 Google 快速分享。三星侧 ShareLive 的
#     quick_share_pref.xml 里 nearby_share_migration_noticed=true；GMS 侧还专门带了
#     MainActivityAliasSamsungGallery / MainActivityAliasSamsungMyFiles 两个别名，
#     也就是相册 / 我的文件里的快速分享入口本来就指向 GMS。
#   - 反过来禁用 GMS 那个做不到：GMS 持有 CHANGE_COMPONENT_ENABLED_STATE，
#     实测 pm disable 之后 0.5 秒内就被它自己重新启用
#     （logcat: setEnabledSetting ... newState = 1 callingPackage = com.google.android.gms），
#     连续探测 50 秒是每 5 秒掰一次，压不住。
#
# 本脚本开机后跑一次，幂等；三星侧不会自己把组件重新启用（实测 60 秒稳定保持禁用）。

CMP=com.samsung.android.app.sharelive/.presentation.main.MainActivity

i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 60 ]; do
    sleep 5
    i=$((i + 1))
done

sleep 20
pm disable --user 0 "$CMP" >/dev/null 2>&1
