# shellcheck shell=bash
SKIPUNZIP=1

# HoneyBoard keeps its predictive-text language models in the CSC partition
# (/prism/sipdb: SOGOUDB for Simplified Chinese, SwiftKey/<lang> for the Latin
# languages) and scans that directory list only while the input method starts up.
# Right after a CSC flash or on a clean first boot /prism can still be missing at
# that moment, the scan comes back empty and the cached prediction status stays
# false for the whole session: candidates are still produced, but no next-word
# prediction is offered until the process is restarted (observed on device
# 2026-12-25: "update cached prediction status : false" for every input event
# during the first minutes after the CHC CSC swap, then true later).
# The same scan list also contains /product/sipdb, which is part of this ROM and
# mounted early, so shipping the databases there makes predictive text available
# from the very first keyboard session instead of depending on the CSC partition.
# Korean (SwiftKey/ko) is intentionally left out: this port drops the Korean
# language anyway.
LOG "- Adding keyboard language models to /product/sipdb"
while IFS= read -r -d '' SIP_FILE; do
    SIP_REL="${SIP_FILE#"$MODPATH"/product/}"
    if [ -d "$SIP_FILE" ]; then
        # Create the directory itself; copying it here would nest a second copy
        # inside the parent that mkdir -p has already made.
        mkdir -p "$WORK_DIR/product/$SIP_REL" || return 1
        SET_METADATA "product" "$SIP_REL" 0 0 755 "u:object_r:system_file:s0" || return 1
    else
        mkdir -p "$WORK_DIR/product/$(dirname "$SIP_REL")" || return 1
        cp -a "$SIP_FILE" "$WORK_DIR/product/$SIP_REL" || return 1
        SET_METADATA "product" "$SIP_REL" 0 0 644 "u:object_r:system_file:s0" || return 1
    fi
done < <(find "$MODPATH/product" -mindepth 1 -print0)
unset SIP_FILE SIP_REL
