import os
import re
import sys

root = sys.argv[1]
wm = os.path.join(root, "smali_classes2", "com", "android", "server", "wm")

# 1. BackgroundActivityStartController.checkBackgroundActivityStart: allow uid 10158.
p = os.path.join(wm, "BackgroundActivityStartController.smali")
s = open(p).read()
if "cond_no_bixbytouch_bal" not in s:
    m = re.search(
        r"\.method public final checkBackgroundActivityStart\([^\n]*\n    \.locals 17\n", s)
    if not m:
        sys.exit("BAL anchor not found in BackgroundActivityStartController.smali")
    inject = (
        "\n    # XqFeng: bixbytouch (uid 10158) is launched by SystemUI long-press but\n"
        "    # Android blocks its WelcomePageActivity as a background activity start.\n"
        "    # Allow that one package for this BAL check only.\n"
        "    move/from16 v0, p1\n\n"
        "    const/16 v1, 0x27ae\n\n"
        "    if-ne v0, v1, :cond_no_bixbytouch_bal\n\n"
        "    sget-object v0, Lcom/android/server/wm/BackgroundActivityStartController$BalVerdict;->ALLOW_BY_DEFAULT:Lcom/android/server/wm/BackgroundActivityStartController$BalVerdict;\n\n"
        "    return-object v0\n\n"
        "    :cond_no_bixbytouch_bal\n"
    )
    s = s[:m.end()] + inject + s[m.end():]
    open(p, "w").write(s)

# 2. WindowManagerService.takeScreenshotToTargetWindowFromCapture: allow uid 10158
#    before the READ_FRAME_BUFFER checkCallingPermission gate (jump to :goto_0).
p = os.path.join(wm, "WindowManagerService.smali")
s = open(p).read()
if "if-eq v2, v3, :goto_0" not in s:
    old = (
        ".method public final takeScreenshotToTargetWindowFromCapture("
        "IIZLandroid/graphics/Rect;IIZZZ)Lcom/samsung/android/view/ScreenshotResult;\n"
        "    .locals 2\n\n"
        "    const/4 p7, 0x1\n"
    )
    new = (
        ".method public final takeScreenshotToTargetWindowFromCapture("
        "IIZLandroid/graphics/Rect;IIZZZ)Lcom/samsung/android/view/ScreenshotResult;\n"
        "    .locals 4\n\n"
        "    invoke-static {}, Landroid/os/Binder;->getCallingUid()I\n\n"
        "    move-result v2\n\n"
        "    const/16 v3, 0x27ae\n\n"
        "    if-eq v2, v3, :goto_0\n\n"
        "    const/4 p7, 0x1\n"
    )
    if old not in s:
        sys.exit("screenshot anchor not found in WindowManagerService.smali")
    s = s.replace(old, new, 1)
    open(p, "w").write(s)

print("t2s_bal_capture_fix: patch applied")
