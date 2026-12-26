# Read by scripts/internal/apply_modules.sh before this file is sourced.
# shellcheck disable=SC2034
SKIPUNZIP=1

# framework-res.apk in this port carries the AOSP platform key, so every system
# app has to carry the same certificate: signature level permissions are granted
# against the framework key, and applications that share a UID (android.uid.system,
# android.uid.phone, ...) are rejected outright when their certificates differ.
#
# On a freshly formatted /data PackageManager rescans every system package and
# drops the Samsung signed ones with
#
#   Failed to scan /system/priv-app/Accessibility: Reconcile failed:
#   Signature mismatch for shared user: SharedUserSetting{8886d46 android.uid.system/1000}
#
# 96 packages were dropped that way, and LocationManagerService then died during
# boot phase 600 because no fused location provider survived the rescan:
#
#   java.lang.IllegalStateException: Unable to find a direct boot aware fused location provider
#   at com.android.server.location.LocationManagerService.onSystemThirdPartyAppsCanStart
#
# This module re-signs every Samsung platform signed APK under system/ and
# product/ with the UN1CA platform key. File modes and SELinux labels live in
# configs/fs_config-* and configs/file_context-*, not in the work dir inodes, so
# replacing the file content in place keeps both intact.

LOG_STEP_IN "- Re-signing Samsung platform APKs with the UN1CA platform key"

_SAMSUNG_PLATFORM_SERIAL="D20995A79C0DAAD6"

# TouchToSearch (Circle to Search) keeps its Samsung signature on purpose.
# liblogsave.so derives the key that decrypts assets/logtag.txt from the APK
# signature and only returns the encrypted config entries when that check
# passes. Re-signed builds log
#
#   E LogSave: Verification failed
#   E BBT.LogTag: java.io.FileNotFoundException:
#
# which leaves the Retrofit base URL empty and crashes the feature with
# "Expected URL scheme 'http' or 'https' but no scheme was found for".
# The privileged permissions this package needs are granted through
# privapp-permissions-com.samsung.android.bixbytouch.xml, so staying on the
# original certificate costs only the signature-only extras.
_PEM="$SRC_DIR/security/aosp_platform.x509.pem"
_PK8="$SRC_DIR/security/aosp_platform.pk8"

command -v signapk > /dev/null 2>&1 || ABORT "signapk is not available in PATH"
[ -f "$_PEM" ] && [ -f "$_PK8" ] || ABORT "The UN1CA platform key is missing from security/"

_DONE=0
_NO_SIG=0
_KEPT=0

for _part in system product; do
    _root="$WORK_DIR/$_part"
    [ -d "$_root" ] || continue

    while IFS= read -r _apk; do
        # Path after stripping $WORK_DIR/ is system/system/priv-app/... on this
        # tree (the system partition root lives in WORK_DIR/system/system), while
        # the old rule only matched system/priv-app/... and never fired. Match the
        # suffix so both layouts (and the product partition) are covered.
        case "$_apk" in
            */priv-app/TouchToSearch/*)
                _KEPT=$((_KEPT + 1))
                continue
                ;;
        esac

        _sig="$(unzip -l "$_apk" 2> /dev/null | grep -oE 'META-INF/[^ ]*\.(RSA|EC|DSA)' | head -1)"
        if [ -z "$_sig" ]; then
            _NO_SIG=$((_NO_SIG + 1))
            continue
        fi

        _serial="$(unzip -p "$_apk" "$_sig" 2> /dev/null \
            | openssl pkcs7 -inform DER -print_certs 2> /dev/null \
            | openssl x509 -noout -serial 2> /dev/null | cut -d= -f2)"
        [ "$_serial" = "$_SAMSUNG_PLATFORM_SERIAL" ] || continue

        if signapk "$_PEM" "$_PK8" "$_apk" "$_apk.resign" > /dev/null 2>&1; then
            mv -f "$_apk.resign" "$_apk"
            _DONE=$((_DONE + 1))
        else
            rm -f "$_apk.resign"
            LOGW "- Could not re-sign ${_apk//$WORK_DIR\//}"
        fi
    done < <(find "$_root" -name "*.apk" -type f)
done

LOG "- Re-signed $_DONE APK(s) with the UN1CA platform key ($_NO_SIG without a v1 signature, $_KEPT kept on the Samsung certificate)"

unset _SAMSUNG_PLATFORM_SERIAL _PEM _PK8 _part _root _apk _sig _serial _DONE _NO_SIG _KEPT
LOG_STEP_OUT
