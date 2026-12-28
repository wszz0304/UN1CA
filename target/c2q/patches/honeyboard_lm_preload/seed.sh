#!/system/bin/sh
# XqFeng: seed the downloaded Simplified Chinese prediction model so a fresh
# data wipe behaves like a finished "下载预测文本模型" download.
LOG=/data/local/tmp/hb_seed.log
echo "seed start $(date) uid=$(id -u) ctx=$(cat /proc/self/attr/current 2>/dev/null)" >> "$LOG" 2>/dev/null
setprop hbseed.state started 2>/dev/null

S=/system/etc/honeyboard_lm
D=/data/user/0/com.samsung.android.honeyboard
mkdir -p "$D/files/zh_cn" "$D/shared_prefs" 2>/dev/null
cp -f "$S/Samsung_1102_r1-19-4-1_ZHsbUNps_GB18030_xt9_big_ALM.ldb" "$D/files/" 2>/dev/null
cp -f "$S/Samsung_1102_r1-34-4-1_ZHsbUNps_ZHTrace_simp_GB13000_pinyin_big.ldb" "$D/files/" 2>/dev/null
cp -f "$S/zh_cn/config.xml" "$D/files/zh_cn/config.xml" 2>/dev/null
cp -f "$S/inputLanguagesDownloadHistory.log" "$D/files/" 2>/dev/null
cp -f "$S/prefs.xml" "$D/shared_prefs/com.samsung.android.honeyboard_preferences.xml" 2>/dev/null
U=$(stat -c %u "$D" 2>/dev/null); G=$(stat -c %g "$D" 2>/dev/null)
if [ -z "$U" ] || [ "$U" = "0" ]; then U=10191; fi
if [ -z "$G" ] || [ "$G" = "0" ]; then G=10191; fi
chown $U:$G "$D/files" "$D/files/zh_cn" "$D/files/zh_cn/config.xml" "$D/files"/*.ldb "$D/files/inputLanguagesDownloadHistory.log" "$D/shared_prefs/com.samsung.android.honeyboard_preferences.xml" 2>/dev/null
chmod 600 "$D/files"/*.ldb "$D/files/zh_cn/config.xml" "$D/shared_prefs/com.samsung.android.honeyboard_preferences.xml" 2>/dev/null
chcon u:object_r:app_data_file:s0 "$D/files" "$D/files/zh_cn" "$D/files/zh_cn/config.xml" "$D/files"/*.ldb "$D/files/inputLanguagesDownloadHistory.log" "$D/shared_prefs/com.samsung.android.honeyboard_preferences.xml" 2>/dev/null

# If HoneyBoard is already running (the boot_completed trigger fires after the
# app has started), kill it so the next start reloads the seeded prefs/model.
# Copy first, then kill: an IME service restart right after the kill must see
# the seeded state, not the old one.
for p in $(pidof com.samsung.android.honeyboard); do kill -9 $p; done
echo "seed done $(date)" >> "$LOG" 2>/dev/null
setprop hbseed.state done 2>/dev/null
exit 0
