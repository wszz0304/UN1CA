# shellcheck shell=bash
SKIPUNZIP=1

# CarLink and CarLife+ come from the locally maintained carlink_carlife module
# (ROM-Work/N9860/07_自编译模块/车联模块). The archive is not checked into this
# repo; override CARLIFE_ZIP when it lives somewhere else.
#
# CarLink has to be a privileged app: installed as a normal /data/app it dies on
# the first WRITE_SECURE_SETTINGS call inside SettingsProvider. CarLife+ is a
# plain user app, so it goes through the preload mechanism and stays
# uninstallable. The 85-entry privapp-permissions list is the one validated on
# device in 2026-11-27 (car link crash triage) and must ship next to the apk,
# otherwise the platform rejects the privileged app at boot.
CARLIFE_ZIP="${CARLIFE_ZIP:-/media/psf/ROMWork/N9860/07_自编译模块/车联模块/carlink_carlife_v1.4.zip}"

if [ ! -f "$CARLIFE_ZIP" ]; then
    ABORT "CarLife archive not found: $CARLIFE_ZIP. CarLife+ is part of the CN build, so a missing archive is a hard error instead of a silent skip"
else
    CARLIFE_TMP="$(mktemp -d)"
    unzip -o -q "$CARLIFE_ZIP" \
        "system/priv-app/CarLink/CarLink.apk" \
        "system/etc/permissions/privapp-permissions-carlink.xml" \
        "apps/CarLifePlus_8.6.7.apk" -d "$CARLIFE_TMP" || return 1

    LOG "- Adding CarLink to /system/priv-app"
    mkdir -p "$WORK_DIR/system/system/priv-app/CarLink"
    cp -a "$CARLIFE_TMP/system/priv-app/CarLink/CarLink.apk" \
        "$WORK_DIR/system/system/priv-app/CarLink/CarLink.apk" || return 1
    SET_METADATA "system" "system/priv-app/CarLink" 0 0 755 "u:object_r:system_file:s0" || return 1
    SET_METADATA "system" "system/priv-app/CarLink/CarLink.apk" 0 0 644 "u:object_r:system_file:s0" || return 1

    LOG "- Adding CarLink privapp permissions"
    mkdir -p "$WORK_DIR/system/system/etc/permissions"
    cp -a "$CARLIFE_TMP/system/etc/permissions/privapp-permissions-carlink.xml" \
        "$WORK_DIR/system/system/etc/permissions/privapp-permissions-carlink.xml" || return 1
    SET_METADATA "system" "system/etc/permissions/privapp-permissions-carlink.xml" 0 0 644 "u:object_r:system_file:s0" || return 1

    # Same <package>==/base.apk layout the preload module already uses for BakaSU,
    # so unica/mods/preload registers it in vpl_apks_count_list.txt afterwards.
    LOG "- Adding CarLife+ to preload apps"
    CARLIFE_PRELOAD_PATH="system/preload/CarLifePlus/com.baidu.carlife.samsung==/base.apk"
    mkdir -p "$WORK_DIR/system/$(dirname "$CARLIFE_PRELOAD_PATH")"
    cp -a "$CARLIFE_TMP/apps/CarLifePlus_8.6.7.apk" "$WORK_DIR/system/$CARLIFE_PRELOAD_PATH" || return 1

    rm -rf "$CARLIFE_TMP"
    # Register the CarLink package in the preload allowlist as well: the
    # installer rejects preload apps that are not listed there.
    CARLIFE_ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    if [ -f "$CARLIFE_ALLOWED_XML" ] && ! grep -q "com.baidu.carlife.samsung" "$CARLIFE_ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"com.baidu.carlife.samsung\"/>\n</config>|" "$CARLIFE_ALLOWED_XML"
    fi

    unset CARLIFE_TMP CARLIFE_PRELOAD_PATH CARLIFE_ALLOWED_XML
fi
unset CARLIFE_ZIP
