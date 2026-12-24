# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-24: keep the S9280/CHC build identity, only expose the real
# device model name.
#
# The ROM takes /system and /product from SM-S9280 (S24 Ultra, CHC) and keeps
# /odm and /vendor from SM-N9860 (Note20 Ultra, TGY). odm/vendor already carry
# ro.product.odm.device=c2q and ro.product.vendor.model=SM-N9860, but product's
# build.prop ships ro.product.product.model=SM-S9280, so the merged
# ro.product.model can resolve to SM-S9280 depending on the boot path. Pin it to
# SM-N9860 so Settings > About phone and `getprop ro.product.model` both report
# the Note20 Ultra.
#
# Deliberately NOT overridden anymore, so the CHC identity stays intact:
#   ro.product.device            -> c2q (from odm)
#   ro.build.product             -> qssi_64 (from product)
#   ro.build.version.incremental -> S9280ZCU6EZK5
#   ro.build.display.id          -> CP2A.260605.016.S9280ZCU6EZK5
LOG "- Exposing SM-N9860 as the product model (S9280/CHC build identity kept)"
SET_PROP "system" "ro.product.model" "SM-N9860"
SET_PROP "product" "ro.product.product.model" "SM-N9860"
