# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: the SmartCapture GalaxyAiGuideProvider dynamic entry "绘图助手"
# (key_air_command) sets visible = AiDrawingRune.SUPPORT_CAPTURE_DRAWING_ASSIST,
# which CoreRune-like code computes as
#   SEC_FLOATING_FEATURE_COMMON_CONFIG_AI_VERSION < "20251"
# Our donor has AI_VERSION 20263, so the old dynamic entry is hidden. Force the
# getter to true so the Advanced-features entry is shown again.
LOG "- Enabling the 绘图助手 (key_air_command) dynamic Settings entry"
DECODE_APK "system" "system/app/SmartCapture/SmartCapture.apk" || return 1
AIDRAW_RUNE="$APKTOOL_DIR/system/app/SmartCapture/SmartCapture.apk/smali_classes2/com/samsung/android/aidrawing/common/rune/AiDrawingRune.smali"
[ -f "$AIDRAW_RUNE" ] || ABORT "AiDrawingRune.smali not found in SmartCapture.apk"

python3 - "$AIDRAW_RUNE" <<'PY' || return 1
import sys

path = sys.argv[1]
s = open(path, encoding='utf-8').read()
old = (
    ".method public final getSUPPORT_CAPTURE_DRAWING_ASSIST()Z\n"
    "    .locals 0\n\n"
    "    sget-boolean p0, Lcom/samsung/android/aidrawing/common/rune/AiDrawingRune;->SUPPORT_CAPTURE_DRAWING_ASSIST:Z\n\n"
    "    return p0\n"
    ".end method"
)
new = (
    ".method public final getSUPPORT_CAPTURE_DRAWING_ASSIST()Z\n"
    "    .locals 0\n\n"
    "    const/4 p0, 0x1\n\n"
    "    return p0\n"
    ".end method"
)
if old in s:
    s = s.replace(old, new, 1)
    open(path, 'w', encoding='utf-8').write(s)
    print("  - forced AiDrawingRune.SUPPORT_CAPTURE_DRAWING_ASSIST to true")
elif new in s:
    print("  - already forced")
else:
    sys.exit("getSUPPORT_CAPTURE_DRAWING_ASSIST smali block not found")
PY
