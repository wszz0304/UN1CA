# shellcheck shell=bash
SKIPUNZIP=1

# Bixby decides what a device can do from the model it reports to its own
# backend, so a supported model is enough to clear the whitelist. The value
# surfaces in three places inside Bixby.apk, all of them a `Build.MODEL` fallback
# behind an Optional: the Phoebus asset request header, the Phoebus TTS request
# config and the RTC conversation handler. Replace exactly those reads with the
# SM-S9280 literal. Everything outside these three classes keeps the real model,
# including the 100+ CameraX/MLKit/S Pen quirk checks that must not see an S24
# Ultra, which is why a blanket Build.MODEL rewrite is wrong here.
LOG "- Spoofing the model Bixby reports (SM-S9280)"
DECODE_APK "system" "system/priv-app/Bixby/Bixby.apk"

BIXBY_ROOT="$APKTOOL_DIR/system/priv-app/Bixby/Bixby.apk"
BIXBY_TARGETS="
smali_classes4/com/samsung/android/bixby/agent/rtcvideo/history/RtcConversationHandler.smali
smali_classes4/com/samsung/android/phoebus/assets/AssetRequestHeader$Builder.smali
smali_classes5/com/samsung/phoebus/audio/beta/TtsRequestConfig$Builder.smali
"
while IFS= read -r BIXBY_SMALI; do
    [ -n "$BIXBY_SMALI" ] || continue
    if [ ! -f "$BIXBY_ROOT/$BIXBY_SMALI" ]; then
        LOGE "Bixby smali not found: $BIXBY_SMALI"
        continue
    fi
    sed -i 's|sget-object \([vp][0-9]*\), Landroid/os/Build;->MODEL:Ljava/lang/String;|const-string \1, "SM-S9280"|' \
        "$BIXBY_ROOT/$BIXBY_SMALI" || return 1
    LOG "- Patched $BIXBY_SMALI"
done <<< "$BIXBY_TARGETS"

unset BIXBY_ROOT BIXBY_TARGETS BIXBY_SMALI
