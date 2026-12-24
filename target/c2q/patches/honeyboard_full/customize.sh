# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# XqFeng: 三星键盘 com.samsung.android.honeyboard 在简体中文下会切到 SOGOU 引擎
#   logcat: "HBD: e updateCurrentEngine, 4653073, SOGOU" 之后
#   kotlin.NotImplementedError -> zi.b.g1 -> FATAL EXCEPTION: main
# 原因：miracle mod 换进来的 Galaxy S26 (m3qksx) 精简版 APK 里没有 Sogou 引擎文件
#   lib/arm64-v8a/libsogouime_sdk.so、classes4.dex、assets/jieba/*、assets/fanlingxi.zip
# 这里换回带 Sogou 引擎的完整版 APK（来自 2026-12-15 那版可用的构建）。
# XqFeng 2026-12-25: the restored apk also has the Cantonese (yue, yue_HK)
# and Traditional Chinese (zh_HK, zh_TW) subtypes removed from res/xml/method.xml,
# so the keyboard language list only offers Simplified Chinese and English
# among the Chinese variants.
LOG "- Restoring full HoneyBoard.apk (with Sogou Chinese engine)"
HONEYBOARD_SRC="$MODPATH/system/app/HoneyBoard/HoneyBoard.apk"
if [ ! -f "$HONEYBOARD_SRC" ]; then
    LOGW "- HoneyBoard.apk missing in $MODPATH, keeping current keyboard"
else
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/app/HoneyBoard/HoneyBoard.apk" 0 0 644 "u:object_r:system_file:s0" || return 1

    # The restored apk is an apktool rebuild, so whatever is left in META-INF is
    # not a valid signature. PackageManager scans /system apps even when they are
    # not uninstallable and drops a package whose signature cannot be verified,
    # which is how the device ended up with no input method at all (`ime list`
    # printed nothing and default_input_method was empty, while the apk was
    # sitting in /system/app). Sign it with the same key scripts/apktool.sh uses
    # for every other rebuilt apk.
    HONEYBOARD_CERT_PREFIX="aosp"
    $ROM_IS_OFFICIAL && HONEYBOARD_CERT_PREFIX="unica"
    HONEYBOARD_DEST="$WORK_DIR/system/system/app/HoneyBoard/HoneyBoard.apk"

    LOG "- Signing HoneyBoard.apk with the ${HONEYBOARD_CERT_PREFIX}_platform key"
    EVAL "signapk \"$SRC_DIR/security/${HONEYBOARD_CERT_PREFIX}_platform.x509.pem\" \"$SRC_DIR/security/${HONEYBOARD_CERT_PREFIX}_platform.pk8\" \"$HONEYBOARD_DEST\" \"$HONEYBOARD_DEST.signed\"" || return 1
    mv -f "$HONEYBOARD_DEST.signed" "$HONEYBOARD_DEST" || return 1

    unset HONEYBOARD_CERT_PREFIX HONEYBOARD_DEST
fi
unset HONEYBOARD_SRC
