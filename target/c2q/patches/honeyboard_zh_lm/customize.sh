# shellcheck shell=bash
SKIPUNZIP=1

# A wiped device boots with no Simplified Chinese prediction model: the keyboard
# offers "请下载预测文本模型", and the download turns out to be three files in the
# app data dir (files/zh_cn/config.xml plus the two XT9 .ldb models, 6.9 MB):
#
#   Samsung_1102_r1-19-4-1_ZHsbUNps_GB18030_xt9_big_ALM.ldb
#   Samsung_1102_r1-34-4-1_ZHsbUNps_ZHTrace_simp_GB13000_pinyin_big.ldb
#
# HoneyBoard already knows how to install these itself: g50/c.smali copies
# whatever sits in assets/lmFromAsset/<language>/ into the app data dir when the
# preloaded version is newer (isNeedToCopyAssetsData, getPreloadedVersionMap,
# default assetDir "lmFromAsset"). Shipping the payload as an APK asset therefore
# makes the first keyboard start behave exactly like a finished download, with no
# network involved.
#
# The APK keeps its inode: fs_config and file_context entries stay valid and the
# platform resign module signs the modified APK afterwards.
HB_APK="$WORK_DIR/system/system/app/HoneyBoard/HoneyBoard.apk"
[ -f "$HB_APK" ] || ABORT "HoneyBoard.apk not found in WORK_DIR"

LOG "- Injecting the Simplified Chinese LM into HoneyBoard (lmFromAsset payload)"
HB_STAGE="$(mktemp -d)" || return 1
mkdir -p "$HB_STAGE/assets/lmFromAsset" || { rm -rf "$HB_STAGE"; return 1; }
cp -a "$MODPATH/files/lmFromAsset/zh_cn" "$HB_STAGE/assets/lmFromAsset/" || { rm -rf "$HB_STAGE"; return 1; }

( cd "$HB_STAGE" && zip -q -X -r "$HB_APK" assets ) || { rm -rf "$HB_STAGE"; return 1; }
rm -rf "$HB_STAGE"

LOG "- Verifying the injected payload"
unzip -l "$HB_APK" | grep -q "assets/lmFromAsset/zh_cn/config.xml" || return 1


# XqFeng: the zip command above invalidates the aosp_platform signature
# (HoneyBoard.apk is signed by honeyboard_full, not by Samsung). PackageManager
# then rejects the whole APK ("No APK Signature Scheme v2 signature"), no IME is
# registered and the keyboard cannot pop up (20261227-0230 build). Re-sign here
# with the same key honeyboard_full used.
HONEYBOARD_CERT_PREFIX="aosp"
$ROM_IS_OFFICIAL && HONEYBOARD_CERT_PREFIX="unica"
LOG "- Re-signing HoneyBoard.apk after the LM injection"
EVAL "signapk \"$SRC_DIR/security/${HONEYBOARD_CERT_PREFIX}_platform.x509.pem\" \"$SRC_DIR/security/${HONEYBOARD_CERT_PREFIX}_platform.pk8\" \"$HB_APK\" \"$HB_APK.signed\"" || return 1
mv -f "$HB_APK.signed" "$HB_APK" || return 1
unset HONEYBOARD_CERT_PREFIX
