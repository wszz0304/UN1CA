# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-22: 统一机型信息到 c2q / SM-N9860。
#
# 移植包里原样留着来源机的字段，关于手机/Play 商店/三星账号设备列表会露馅：
#   ro.product.device            = e3q              (SM-S908E / S22 Ultra)
#   ro.build.product             = e3q
#   ro.product.product.model     = SM-S908E
#   ro.build.version.incremental = S9280ZHS6EZK1    (SM-S9280 / S24 Ultra)
#   ro.build.display.id          = CP2A.260605.016.S9280ZHS6EZK1
# 连起来 ro.build.fingerprint = samsung/c2qzhx/e3q:17/CP2A.260605.016/S9280ZHS6EZK1:user/release-keys
# 所以这里把 device / 增量版本号 / 产品型号统一成本机，fingerprint 由 init 自动派生。
LOG "- Unifying model info to c2q / SM-N9860"
SET_PROP "system" "ro.product.device" "c2q"
SET_PROP "system" "ro.build.product" "c2q"
SET_PROP "system" "ro.build.version.incremental" "N9860ZHS6EZK1"
SET_PROP "system" "ro.build.display.id" "CP2A.260605.016.N9860ZHS6EZK1"
SET_PROP "product" "ro.product.product.model" "SM-N9860"
