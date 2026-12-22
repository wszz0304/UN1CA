# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: 港版 c2q 精简（用户点名清单，2026-12-22）
# 只删应用目录，保留 etc/permissions 下的 privapp-permissions-*.xml（对已不存在的包授权无副作用）。

LOG "- Removing Samsung Smart Suggestions"
DELETE_FROM_WORK_DIR "system" "system/priv-app/SamsungSmartSuggestions" || return 1

LOG "- Removing AR emoji chain (AREmoji/LiveEffectService/StickerFaceARAvatar/StickerCenter)"
DELETE_FROM_WORK_DIR "system" "system/priv-app/AREmoji"             || return 1
# XqFeng 2026-12-22: DressRoom 必须保留 —— 它不只是 AR 表情，还是「壁纸和风格」
# 唯一的 SET_AS_WALLPAPER 处理者；删掉后相册「设置为壁纸」会被 AODService 抢走，
# 弹出 AOD 时钟样式编辑器（预览变成窄条图片），而不是壁纸裁剪界面。
# DELETE_FROM_WORK_DIR "system" "system/priv-app/DressRoom"           || return 1
DELETE_FROM_WORK_DIR "system" "system/priv-app/LiveEffectService"   || return 1
DELETE_FROM_WORK_DIR "system" "system/priv-app/StickerFaceARAvatar" || return 1
DELETE_FROM_WORK_DIR "system" "system/app/StickerCenter"            || return 1

LOG "- Removing Family Link parental controls (Google)"
DELETE_FROM_WORK_DIR "product" "priv-app/FamilyLinkParentalControls" || return 1

LOG "- Removing Kids mode installer and Parental care"
DELETE_FROM_WORK_DIR "system" "system/app/KidsHome_Installer" || return 1
DELETE_FROM_WORK_DIR "system" "system/app/ParentalCare"       || return 1

LOG "- Removing Android Auto stub"
DELETE_FROM_WORK_DIR "product" "priv-app/AndroidAutoStub" || return 1

LOG "- Removing print stack"
DELETE_FROM_WORK_DIR "system" "system/app/PrintSpooler"                     || return 1
DELETE_FROM_WORK_DIR "system" "system/app/GooglePrintRecommendationService" || return 1
