# shellcheck shell=bash
SKIPUNZIP=1

# A freshly wiped device boots with RAM Plus enabled at 4096 MB, because
# Settings.Global only gets ram_expand_size once SmartManager materialises its
# default. There is no defaults.xml hook for this key, so the value is written
# once at the end of the first boot by a small init service.
#
# The service runs as root: the settings CLI needs WRITE_SECURE_SETTINGS, and
# the init domain does not carry it. It is a one shot guarded by
# /data/misc/ramplus_off.applied, so turning RAM Plus back on later survives a
# reboot.
#
# Still to be confirmed on device after the next build: whether the seclabel
# below is accepted by this policy (drop the line to fall back to the init
# domain if the service is refused at start).
LOG "- Adding the one-shot RAM Plus off service"
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/init/ramplus_off.rc" \
    0 0 644 "u:object_r:system_file:s0" || return 1
ADD_TO_WORK_DIR "$MODPATH/files" "system" "etc/ramplus_off.sh" \
    0 0 755 "u:object_r:system_file:s0" || return 1
