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

# XqFeng: seed the HoneyBoard zh_CN prediction model before HoneyBoard starts.
on post-fs-data
    exec u:r:su:s0 root root -- /system/bin/sh /system/etc/honeyboard_lm/seed.sh

# XqFeng: after a wipe PackageManager recreates the app data dir later in boot and
# drops the post-fs-data copy. Seed again at boot_completed; seed.sh copies the
# payload and then kills the already-started HoneyBoard so it loads the seeded state.
on property:sys.boot_completed=1
    exec u:r:su:s0 root root -- /system/bin/sh /system/etc/honeyboard_lm/seed.sh
RC
fi
unset DEST INITRC
