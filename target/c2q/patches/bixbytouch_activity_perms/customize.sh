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
