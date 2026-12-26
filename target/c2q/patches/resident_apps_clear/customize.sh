# shellcheck shell=bash
SKIPUNZIP=1

# SmartManager ("Device care" / com.samsung.android.sm_cn) lets the user pin a
# list of apps that stay resident and cannot be put to sleep. Nothing pins them
# by default in the UI, but the key it reads is absent on a fresh device, so the
# app falls back to its own built-in recommendation and keeps a few packages
# resident. The key has no defaults.xml hook, so it is written empty once on the
# first boot by a small init service, which means the list starts out cleared
# and the user can still add entries afterwards.
#
# The key name comes from SmartManagerCN strings: ram.resident (read through
# Settings), next to key_memory_resident_apps / key_resident_apps, which are the
# fragment argument names, and ram_expand_size, which ramplus_off already owns.
#
# Needs confirmation on a freshly flashed device: whether an empty string is what
# SmartManager interprets as "no resident apps" or whether it expects a specific
# sentinel. If the memory page shows it as unset again, the next step is to patch
# the default inside SmartManagerCN.apk instead.
LOG "- Adding the one-shot resident apps clear service"
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/init/resident_apps_clear.rc" \
    0 0 644 "u:object_r:system_file:s0" || return 1
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/resident_apps_clear.sh" \
    0 0 755 "u:object_r:system_file:s0" || return 1
