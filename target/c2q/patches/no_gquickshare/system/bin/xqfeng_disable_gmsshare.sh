#!/system/bin/sh
# XqFeng 2026-12-22: 屏蔽 Google 快速分享（GMS Nearby Sharing）
# 现象：分享面板里出现两个「快速分享」——一个是三星 ShareLive，另一个是
#       com.google.android.gms/.nearby.sharing.main.MainActivity。
# 该组件禁用后 GMS 会自己把它重新启用，所以开机后补几次。
# 通过 /system/bin/su 进入 u:r:ksu:s0 域执行，避免 init 域被 SELinux 拦。

i=0
while [ "$i" -lt 30 ]; do
    [ "$(getprop sys.boot_completed)" = "1" ] && break
    sleep 5
    i=$((i + 1))
done

n=0
while [ "$n" -lt 3 ]; do
    sleep 20
    pm disable --user 0 com.google.android.gms/.nearby.sharing.main.MainActivity >/dev/null 2>&1
    n=$((n + 1))
done
