# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng (main-Cn): the upstream unica/patches/adb module only runs for $DEBUG
# builds. On the China line adb has to be usable from the first boot so the log
# of the setup wizard can be captured before developer options are enabled.
# Android 17's AdbService$Lifecycle derives adb_enabled from
# persist.sys.usb.config (onBootPhase 0x226) and writes the global setting
# itself, so appending ",adb" to the USB config is enough to start adbd.
LOG "- Enabling USB debugging by default"
SET_PROP_IF_DIFF "product" "persist.sys.usb.config" "$(GET_PROP "product" "persist.sys.usb.config"),adb"
SET_PROP_IF_DIFF "odm" "persist.sys.usb.config" "$(GET_PROP "odm" "persist.sys.usb.config"),adb"
SET_PROP_IF_DIFF "odm_dlkm" "persist.sys.usb.config" "$(GET_PROP "odm_dlkm" "persist.sys.usb.config"),adb"
SET_PROP_IF_DIFF "system_dlkm" "persist.sys.usb.config" "$(GET_PROP "system_dlkm" "persist.sys.usb.config"),adb"
SET_PROP_IF_DIFF "vendor" "persist.sys.usb.config" "$(GET_PROP "vendor" "persist.sys.usb.config"),adb"
SET_PROP_IF_DIFF "vendor_dlkm" "persist.sys.usb.config" "$(GET_PROP "vendor_dlkm" "persist.sys.usb.config"),adb"

# Disable adb authorization (ro.adb.secure=0): a freshly wiped data partition has
# no adb_keys, and a host cannot accept the RSA prompt without a UI session.
SET_PROP_IF_DIFF "system" "ro.adb.secure" "0"
SET_PROP_IF_DIFF "vendor" "ro.adb.secure" "0"

# Keep the unica debug-build logging defaults too.
SET_PROP "system" "ro.logd.kernel" "true"
SET_PROP_IF_DIFF "system" "persist.log.semlevel" "0xFFFFFFFF"

if [ -f "$WORK_DIR/system/system/etc/init/hw/init.usb.rc" ]; then
    if ! grep -q "persist.vendor.radio.port_index" "$WORK_DIR/system/system/etc/init/hw/init.usb.rc"; then
        {
            echo ""
            echo "on property:persist.vendor.radio.port_index=\"\""
            echo "    setprop sys.usb.config adb"
        } >> "$WORK_DIR/system/system/etc/init/hw/init.usb.rc"
    fi
fi


# XqFeng: on a user build adbd ignores ro.adb.secure=0 (ALLOW_ADBD_NO_AUTH is not
# compiled in), so the RSA authorization prompt still appears after a data wipe.
# /adb_keys points to /product/etc/security/adb_keys: preload the maintainer's
# adb public key there so the host is authorized from the very first boot.
LOG "- Installing the host ADB public key to /product/etc/security/adb_keys"
ADB_KEYS_DIR="$WORK_DIR/product/etc/security"
mkdir -p "$ADB_KEYS_DIR" || return 1
cp -f "$MODPATH/adb_keys" "$ADB_KEYS_DIR/adb_keys" || return 1
chmod 0644 "$ADB_KEYS_DIR/adb_keys" || return 1
SET_METADATA "product" "etc/security/adb_keys" 0 0 644 "u:object_r:adb_keys_file:s0" || return 1
unset ADB_KEYS_DIR
