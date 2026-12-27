# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: integrate the two services.jar module fixes validated on device 2026-12-27.
#  - BackgroundActivityStartController.checkBackgroundActivityStart: allow uid 10158
#    (com.samsung.android.bixbytouch) so SystemUI's long-press can open WelcomePageActivity.
#  - WindowManagerService.takeScreenshotToTargetWindowFromCapture: allow uid 10158 before
#    the READ_FRAME_BUFFER checkCallingPermission gate (instead of changing framework-res
#    protectionLevel, which broke zygote when rebuilt with apktool).
LOG "- Allowing Bixby Touch through the background-activity-start check and screenshot gate"
DECODE_APK "system" "system/framework/services.jar" || return 1
python3 "$MODPATH/patch.py" "$APKTOOL_DIR/system/framework/services.jar" || return 1
