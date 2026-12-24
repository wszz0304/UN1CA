# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-24: keep the S9280/CHC build identity, only expose the real
# device model.
#
# The ROM takes /system and /product from SM-S9280 (S24 Ultra, CHC) and keeps
# /odm and /vendor from SM-N9860 (Note20 Ultra, TGY). The CHC side ships
# ro.product.system.model=SM-S9280 and ro.product.product.model=SM-S9280, so
# depending on the boot path the merged ro.product.model can resolve to
# SM-S9280. Pin every model property to SM-N9860 so Settings > About phone and
# `getprop ro.product.model` both report the Note20 Ultra.
#
# ro.product.device MUST be overridden too: the CHC /system/build.prop carries a
# plain "ro.product.device=e3q" line, init loads it before vendor/odm, and a
# previous "ro." value is never replaced, so ro.product.vendor.device=c2q and
# ro.product.odm.device=c2q never win. Without this line the device reports
# e3q, which also breaks the c2q assertion of every TWRP kernel/OTA zip.
#
# Deliberately NOT overridden, so the CHC identity stays intact:
#   ro.product.name              -> c2qzhx (already from odm/vendor)
#   ro.build.version.incremental -> S9280ZCU6EZK5
#   ro.build.display.id          -> CP2A.260605.016.S9280ZCU6EZK5
#   ro.build.fingerprint         -> untouched, keeps the SM-S9280/e3q segments
#
# ro.build.product is legacy but still readable through `getprop`, and the CHC
# build.prop leaves it at qssi_64; pin it to the real device codename so adb
# reports c2q instead of a generic qssi value.
LOG "- Exposing SM-N9860 as the product model (S9280/CHC build identity kept)"
SET_PROP "system" "ro.product.model" "SM-N9860"
SET_PROP "system" "ro.product.system.model" "SM-N9860"
SET_PROP "product" "ro.product.product.model" "SM-N9860"
SET_PROP "system" "ro.product.device" "c2q"
SET_PROP "system" "ro.build.product" "c2q"
