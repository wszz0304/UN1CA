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
if [ -f "$MODPATH/system/app/HoneyBoard/HoneyBoard.apk" ]; then
    ADD_TO_WORK_DIR "$MODPATH" "system" "system/app/HoneyBoard/HoneyBoard.apk" 0 0 644 "u:object_r:system_file:s0" || return 1
else
    LOGW "- HoneyBoard.apk missing in $MODPATH, keeping current keyboard"
fi
