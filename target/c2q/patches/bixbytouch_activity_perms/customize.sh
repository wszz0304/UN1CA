# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: TouchToSearch keeps the Samsung certificate (its LogSave self-check
# requires that), so it no longer shares the platform signature. That loses
# android.permission.MANAGE_ACTIVITY_TASKS, whose protectionLevel is
# "signature|recents" -- not "privileged" -- so a privapp allowlist alone cannot
# grant it and the long-press flow dies with
#   SecurityException: Requires MANAGE_ACTIVITY_TASKS or RETRIEVE_WINDOW_CONTENT.
# Add "privileged" to that one protection level and allowlist the permission for
# bixbytouch, so the permission is install-granted again without re-signing T2S.
LOG "- Granting Bixby Touch MANAGE_ACTIVITY_TASKS with a privileged allowlist entry"
FW_MANIFEST="$APKTOOL_DIR/system/framework/framework-res.apk/AndroidManifest.xml"
if [ ! -f "$FW_MANIFEST" ]; then
    DECODE_APK "system" "system/framework/framework-res.apk"
fi

if ! grep -q 'android:name="android.permission.MANAGE_ACTIVITY_TASKS"' "$FW_MANIFEST"; then
    ABORT "framework-res manifest has no MANAGE_ACTIVITY_TASKS declaration"
fi

# Only touch the declaration line (it carries protectionLevel), not uses-permission.
sed -i -E '/android:name="android\.permission\.MANAGE_ACTIVITY_TASKS"/{
    s/android:protectionLevel="signature\|recents"/android:protectionLevel="signature|privileged|recents"/
    s/android:protectionLevel="signature"/android:protectionLevel="signature|privileged"/
}' "$FW_MANIFEST"

PRIV_PERMS="$WORK_DIR/system/system/etc/permissions/privapp-permissions-com.samsung.android.bixbytouch.xml"
[ -f "$PRIV_PERMS" ] || ABORT "privapp-permissions-com.samsung.android.bixbytouch.xml not found"
if ! grep -q "android.permission.MANAGE_ACTIVITY_TASKS" "$PRIV_PERMS"; then
    sed -i 's|</privapp-permissions>|        <permission name="android.permission.MANAGE_ACTIVITY_TASKS"/>\n    </privapp-permissions>|' "$PRIV_PERMS"
fi
grep -q "android.permission.MANAGE_ACTIVITY_TASKS" "$PRIV_PERMS" || ABORT "failed to add MANAGE_ACTIVITY_TASKS to the privapp allowlist"

unset FW_MANIFEST PRIV_PERMS

# XqFeng: making MANAGE_ACTIVITY_TASKS "privileged" also makes the platform
# enforce the privapp allowlist for every privileged app that used to get it by
# signature. That revoked it from SystemUI (getTaskOrganizerController ->
# SecurityException in SystemUIInitializer -> SystemUI crash loop), Launcher and
# several Samsung services. Allowlist the same permission for every requester
# that lost it (20261227-0740 build: 10 packages granted=true -> 0 after the
# change). SystemUI had no privapp allowlist file, so create one.
ACTIVITY_TASK_PKGS="
com.android.systemui
com.sec.android.app.launcher
com.samsung.android.app.telephonyui
com.sec.android.app.safetyassurance
com.samsung.android.aremoji
com.samsung.android.earthquakewarning
com.samsung.android.smartcopywriting
com.samsung.android.inputshare
com.samsung.android.service.aircommand
com.samsung.android.vdc
com.samsung.android.app.spage
com.android.shell
com.samsung.android.call.plugin
com.samsung.android.smartmeeting
com.samsung.android.smartsuggestions
com.samsung.android.callassistant
com.sec.android.app.camera
"
for ACTIVITY_TASK_PKG in $ACTIVITY_TASK_PKGS; do
    ACTIVITY_TASK_XML="$(grep -l "package=\"$ACTIVITY_TASK_PKG\"" \
        "$WORK_DIR/system/system/etc/permissions"/privapp-permissions-*.xml 2>/dev/null | head -1)"
    if [ -z "$ACTIVITY_TASK_XML" ] && [ "$ACTIVITY_TASK_PKG" = "com.android.systemui" ]; then
        # SystemUI is a system_ext app (its APK is /system/system_ext/priv-app/...),
        # so checkPrivilegedPermissionAllowlist() only reads the system_ext allowlist
        # (SystemConfig keeps one allowlist per partition). The /system copy did
        # NOT restore the grant and SystemUI kept crash-looping (20261227-1344).
        ACTIVITY_TASK_XML="$WORK_DIR/system/system/system_ext/etc/permissions/privapp-permissions-com.android.systemui.xml"
        cat > "$ACTIVITY_TASK_XML" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<permissions>
    <privapp-permissions package="com.android.systemui">
        <permission name="android.permission.MANAGE_ACTIVITY_TASKS"/>
    </privapp-permissions>
</permissions>
XML
        SET_METADATA "system" "system/system_ext/etc/permissions/privapp-permissions-com.android.systemui.xml" 0 0 644 "u:object_r:system_file:s0" || return 1
    fi
    [ -n "$ACTIVITY_TASK_XML" ] || continue
    # Check the package's own <privapp-permissions> block. A plain grep over the
    # whole file is fooled by a <signature-permissions> block that also lists the
    # permission (e.g. com.samsung.android.inputshare), and a file may hold many
    # packages (privapp-permissions-platform.xml).
    python3 - "$ACTIVITY_TASK_XML" "$ACTIVITY_TASK_PKG" <<'PY'
import re, sys
path, pkg = sys.argv[1], sys.argv[2]
s = open(path, encoding='utf-8').read()
m = re.search(r'<privapp-permissions\b[^>]*package="' + re.escape(pkg) + r'"[^>]*>.*?</privapp-permissions>', s, re.S)
if m and 'MANAGE_ACTIVITY_TASKS' not in m.group(0):
    blk = m.group(0)
    i = blk.rfind('</privapp-permissions>')
    s = s[:m.start()] + blk[:i] + '        <permission name="android.permission.MANAGE_ACTIVITY_TASKS"/>\n    ' + blk[i:] + s[m.end():]
    open(path, 'w', encoding='utf-8').write(s)
PY
done
unset ACTIVITY_TASK_PKGS ACTIVITY_TASK_PKG ACTIVITY_TASK_XML
