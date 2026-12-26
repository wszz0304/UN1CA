# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: KernelSU's sucompat redirects /system/bin/su to /data/adb/ksud, which
# the BakaSU manager normally installs into /data. After a TWRP data wipe that
# file is gone and even allow_shell=1 no longer helps: the su/stat hooks check
# that KSUD_PATH exists before redirecting. Ship the same ksud (libksud.so from
# the installed manager APK, 6079876 bytes) on the system image and copy it in
# post-fs-data (before zygote -> before KernelSU's on_post_fs_data loads the
# allowlist). allow_shell=1 is already on the kernel command line.
LOG "- Installing the KernelSU ksud binary and enabling shell su on first boot"
KSKUD_SOURCE="$MODPATH/ksud"
KSKUD_PATH="system/etc/ksu/ksud"
mkdir -p "$WORK_DIR/system/system/etc/ksu" || return 1
cp -f "$KSKUD_SOURCE" "$WORK_DIR/system/$KSKUD_PATH" || return 1
chmod 0755 "$WORK_DIR/system/$KSKUD_PATH"
SET_METADATA "system" "$KSKUD_PATH" 0 0 755 "u:object_r:system_file:s0" || return 1
cp -f "$MODPATH/allowlist" "$WORK_DIR/system/system/etc/ksu/.allowlist" || return 1
SET_METADATA "system" "system/etc/ksu/.allowlist" 0 0 600 "u:object_r:system_file:s0" || return 1
cp -f "$MODPATH/seed.sh" "$WORK_DIR/system/system/etc/ksu/seed.sh" || return 1
chmod 0755 "$WORK_DIR/system/system/etc/ksu/seed.sh"
SET_METADATA "system" "system/etc/ksu/seed.sh" 0 0 755 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/ksu" 0 0 755 "u:object_r:system_file:s0" || return 1

INITRC="$WORK_DIR/system/system/etc/init/hw/init.usb.rc"
if [ -f "$INITRC" ] && ! grep -q '/system/etc/ksu/ksud' "$INITRC"; then
    cat >> "$INITRC" <<'RC'

# XqFeng (shell su default): make KernelSU's /data/adb/ksud exist before zygote.
on post-fs-data
    copy /system/etc/ksu/ksud /data/adb/ksud
    chown root root /data/adb/ksud
    chmod 0755 /data/adb/ksud
    exec - root root -- /system/bin/sh /system/etc/ksu/seed.sh
RC
fi
unset KSKUD_SOURCE KSKUD_PATH INITRC
