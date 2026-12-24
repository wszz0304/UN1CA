CERT_PREFIX="aosp"
$ROM_IS_OFFICIAL && CERT_PREFIX="unica"

if [ ! -f "$SRC_DIR/security/${CERT_PREFIX}_platform.x509.pem" ]; then
    ABORT "File not found: security/${CERT_PREFIX}_platform.x509.pem"
fi

if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge 36 ]; then
    APPLY_PATCH "system" "system/framework/services.jar" \
        "$MODPATH/services.jar/0002-Allow-custom-platform-signature-oneui85.patch"
else
    APPLY_PATCH "system" "system/framework/services.jar" \
        "$MODPATH/services.jar/0001-Allow-custom-platform-signature.patch"
fi

CERT_SIGNATURE="$(sed "/CERTIFICATE/d" "$SRC_DIR/security/${CERT_PREFIX}_platform.x509.pem" | tr -d "\n" | base64 -d | xxd -p -c 0 | tr -d "\n")"
# XqFeng: the generic SMALI_PATCH helper mangles very long values (writes bare hex lines).
# Inject the certificate as one quoted const-string instead.
DECODE_APK "system" "system/framework/services.jar" || return 1
python3 "$MODPATH/apply_cert.py" \
    "$APKTOOL_DIR/system/framework/services.jar/smali_classes2/com/android/server/pm/InstallPackageHelper.smali" \
    "$CERT_SIGNATURE" || ABORT "Failed to inject custom platform signature"
LOG "- Injected custom platform signature (${#CERT_SIGNATURE} hex chars)"

unset CERT_PREFIX CERT_SIGNATURE
