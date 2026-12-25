# shellcheck shell=bash
# 0003 reads SystemServiceManager.mCurrentPhase from another package. Make sure the field is there and public, as a
# wrong guess would only show up on the device as an IllegalAccessError.
#
# XqFeng, main-Cn only: the framework.jar patch now drops HideAppListUtils into smali_classes7 instead of
# smali_classes6. This donor's framework.jar is already packed to the dex limits (six buckets, 6k-8k classes each);
# adding the two classes to smali_classes6 pushed a constant index past 65535 and apktool died with
# "Unsigned short value out of range: 65548" while writing Lcom/android/internal/util/ArrayUtils;->cloneOrNull.
# A fresh bucket has all the headroom the two classes need. Revert to smali_classes6 if upstream reshuffles the dexes.
DECODE_APK "system" "system/framework/services.jar" || return 1

_F="$(find "$APKTOOL_DIR/system/framework/services.jar" -type f -path "*/com/android/server/SystemServiceManager.smali" -print -quit)"
if [ ! -f "$_F" ] || [ "$(grep -cE '^\.field .*\bmCurrentPhase:I$' "$_F")" != "1" ]; then
    ABORT "SystemServiceManager.mCurrentPhase not found in services.jar"
    return 1
fi

LOG "- Making SystemServiceManager.mCurrentPhase public"
sed -i -E '/^\.field .*\bmCurrentPhase:I$/{s/^\.field ((public|protected|private) )?/.field public /}' "$_F" || return 1
unset _F
