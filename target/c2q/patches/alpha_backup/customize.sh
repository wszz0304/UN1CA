# shellcheck shell=bash
SKIPUNZIP=1

# Alpha Backup Pro is the user's licensed copy pulled from the device itself
# (com.ruet_cse_1503050.ragib.appbackup.pro 34.0.8, 8.8 MB, native busybox libs
# bundled in the apk so no split libs are needed). It rides the preload
# mechanism like CarLife+: the package stays on the data partition, survives the
# first boot and cannot be uninstalled by the user, but Play Store style updates
# still apply on top of it.
ALPHA_APK="${ALPHA_APK:-/media/psf/ROMWork/c2q/133_国行精简与集成_20261225/apk/AlphaBackupPro-34.0.8.apk}"
ALPHA_PKG="com.ruet_cse_1503050.ragib.appbackup.pro"
ALPHA_PRELOAD="system/preload/AlphaBackupPro/$ALPHA_PKG==/base.apk"

if [ ! -f "$ALPHA_APK" ]; then
    ABORT "Alpha Backup Pro apk not found: $ALPHA_APK. The ROM ships it by default, so a missing apk is a hard error instead of a silent skip"
    # the exit above makes the rest of this patch unreachable when the file is gone
else
    LOG "- Adding Alpha Backup Pro to preload apps"
    mkdir -p "$WORK_DIR/system/$(dirname "$ALPHA_PRELOAD")" || return 1
    cp -a "$ALPHA_APK" "$WORK_DIR/system/$ALPHA_PRELOAD" || return 1
    chmod 0644 "$WORK_DIR/system/$ALPHA_PRELOAD"

    # The preload installer only accepts packages listed here; every Samsung
    # preload app is registered, so add ours right before the closing tag.
    ALLOWED_XML="$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml"
    if [ -f "$ALLOWED_XML" ] && ! grep -q "$ALPHA_PKG" "$ALLOWED_XML"; then
        sed -i "s|</config>|\t<allowed-system-preload package=\"$ALPHA_PKG\"/>\n</config>|" "$ALLOWED_XML"
    fi
fi
unset ALPHA_APK ALPHA_PKG ALPHA_PRELOAD ALLOWED_XML
