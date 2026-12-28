# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: the module-verified way to preload the Simplified Chinese prediction
# model. The files live in /data/user/0/com.samsung.android.honeyboard (not in
# the APK's lmFromAsset payload: isNeedToCopyAssetsData is gated by a static
# flag that this HoneyBoard never sets). Seed them at post-fs-data, before
# HoneyBoard's process starts.
LOG "- Installing the HoneyBoard zh_CN prediction model seed payload"
DEST="$WORK_DIR/system/system/etc/honeyboard_lm"
mkdir -p "$DEST/zh_cn" || return 1
cp -f "$MODPATH/lm/"*.ldb "$DEST/" || return 1
cp -f "$MODPATH/lm/zh_cn/config.xml" "$DEST/zh_cn/config.xml" || return 1
cp -f "$MODPATH/inputLanguagesDownloadHistory.log" "$DEST/" || return 1
cp -f "$MODPATH/prefs.xml" "$DEST/" || return 1
cp -f "$MODPATH/seed.sh" "$DEST/seed.sh" || return 1
chmod 0755 "$DEST/seed.sh"
chmod 0600 "$DEST/"*.ldb "$DEST/zh_cn/config.xml" "$DEST/prefs.xml" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm" 0 0 755 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/zh_cn" 0 0 755 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/seed.sh" 0 0 755 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/Samsung_1102_r1-19-4-1_ZHsbUNps_GB18030_xt9_big_ALM.ldb" 0 0 600 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/Samsung_1102_r1-34-4-1_ZHsbUNps_ZHTrace_simp_GB13000_pinyin_big.ldb" 0 0 600 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/zh_cn/config.xml" 0 0 600 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/inputLanguagesDownloadHistory.log" 0 0 644 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/honeyboard_lm/prefs.xml" 0 0 600 "u:object_r:system_file:s0" || return 1

INITRC="$WORK_DIR/system/system/etc/init/hw/init.usb.rc"
if [ -f "$INITRC" ] && ! grep -q '/system/etc/honeyboard_lm/seed.sh' "$INITRC"; then
    cat >> "$INITRC" <<'RC'

# XqFeng: seed the HoneyBoard zh_CN prediction model after boot. init's exec
# action did not run here (neither '-' nor u:r:su:s0 seclabel).
# 2026-12-28: a KernelSU module service.sh that waits for sys.boot_completed
# and then runs seed.sh DOES work (candidates 200 verified on device). That
# proves the timing (boot_completed) and script are right, so the earlier
# failure is the init service itself - most likely the seclabel u:r:su:s0
# transition. Drop it (runs in the default init domain) and add a second
# variant with the shell domain as a probe. Both are idempotent; seed.sh
# writes a log marker to /data/local/tmp/hb_seed.log and setprop hbseed.state.
service honeyboard_lm_seed /system/bin/sh /system/etc/honeyboard_lm/seed.sh
    class late_start
    user root
    group root
    oneshot

service honeyboard_lm_seed_shell /system/bin/sh /system/etc/honeyboard_lm/seed.sh
    class late_start
    user root
    group root
    oneshot
    seclabel u:r:shell:s0

on property:sys.boot_completed=1
    start honeyboard_lm_seed
    start honeyboard_lm_seed_shell
RC
fi
unset DEST INITRC
