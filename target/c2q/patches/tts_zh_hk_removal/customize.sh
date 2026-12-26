# shellcheck shell=bash
SKIPUNZIP=1

# The source firmware ships five Samsung TTS voices; Cantonese (zh_HK) is the
# one that is not wanted on this port, while zh_CN / zh_TW / en_US stay.
#
#   system/app/SamsungTTSVoice_zh_HK_f00/SamsungTTSVoice_zh_HK_f00.apk
#   system/etc/sysconfig/preinstalled-packages-com.samsung.SMT.lang_zh_hk_f00.xml
#
# The sysconfig entry has to go with the apk: it makes PackageManager treat the
# voice as a preinstalled app, and leaving it behind logs a missing-package
# error on every boot.
#
# Revert by deleting this module.
LOG "- Removing the Cantonese Samsung TTS voice"
DELETE_FROM_WORK_DIR "system" "system/app/SamsungTTSVoice_zh_HK_f00" || return 1
DELETE_FROM_WORK_DIR "system" \
    "system/etc/sysconfig/preinstalled-packages-com.samsung.SMT.lang_zh_hk_f00.xml" || return 1
