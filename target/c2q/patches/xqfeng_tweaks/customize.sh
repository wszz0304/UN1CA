# shellcheck shell=bash
SKIPUNZIP=1

# RAM Plus and the SmartManager resident app list cannot be defaulted from
# defaults.xml, and an init one shot service is refused on this device (the
# script never runs, verified twice on device). Both keys need
# WRITE_SECURE_SETTINGS, so they are written by a BakaSu module instead: the
# module is shipped inside the image and installed once from the BakaSu app.
LOG "- Packing the XqFeng default tweaks BakaSu module"
XQ_TWEAKS_OUT="$WORK_DIR/system/system/etc/XqFengTweaks"
mkdir -p "$XQ_TWEAKS_OUT" || return 1
for f in module.prop service.sh; do
    cp -f "$MODPATH/files/module/$f" "$XQ_TWEAKS_OUT/$f" || return 1
done
chmod 755 "$XQ_TWEAKS_OUT/service.sh" || return 1
( cd "$XQ_TWEAKS_OUT" && rm -f XqFengTweaks.zip && zip -q -r XqFengTweaks.zip module.prop service.sh ) || return 1
rm -f "$XQ_TWEAKS_OUT/module.prop" "$XQ_TWEAKS_OUT/service.sh" || return 1
SET_METADATA "system" "system/etc/XqFengTweaks/XqFengTweaks.zip" 0 0 644 "u:object_r:system_file:s0" || return 1
SET_METADATA "system" "system/etc/XqFengTweaks" 0 0 755 "u:object_r:system_file:s0" || return 1
