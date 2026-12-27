# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-28: report the SM-S9280 (S24 Ultra CHC) model, like the master
# branch does.
#
# master builds the c2q port from the SM-S928N/KOO donor, so its `ro.product.model`
# (and Build.MODEL) is the S24 Ultra model; Bixby's provisioning request carries
# x-device-model-name: SM-S928N and passes the server-side model whitelist with no
# hook at all. Our CN line sources SM-S9280/CHC - the same S24 Ultra donor family.
# The previous model_info values pinned the model to the physical SM-N9860, so
# Bixby sent x-device-model-name: SM-N9860 and the server answered
# SVC_UNAVAILABLE_MODEL_NAME / White list: false. Revert the three model props to
# the CHC donor's SM-S9280 so Bixby works without LSPosed / DeviceSpoof.
#
# The device codename still has to be c2q: the CHC /system/build.prop carries a
# plain "ro.product.device=e3q" line, init loads it before vendor/odm, and a
# previous "ro." value is never replaced. Without the pin below every TWRP
# kernel/OTA zip asserts on e3q instead of c2q. ro.build.product is legacy but
# still readable through `getprop`; the CHC build.prop leaves it at qssi_64.
#
# Deliberately NOT overridden, so the CHC identity stays intact:
#   ro.build.version.incremental -> S9280ZCU6EZK5
#   ro.build.display.id          -> CP2A.260605.016.S9280ZCU6EZK5
#   ro.build.fingerprint         -> untouched, keeps the SM-S9280/e3q segments
LOG "- Reporting SM-S9280 as the product model (CHC donor identity, device c2q)"
SET_PROP "system" "ro.product.model" "SM-S9280"
SET_PROP "system" "ro.product.system.model" "SM-S9280"
SET_PROP "product" "ro.product.product.model" "SM-S9280"
SET_PROP "system" "ro.product.device" "c2q"
SET_PROP "system" "ro.build.product" "c2q"
