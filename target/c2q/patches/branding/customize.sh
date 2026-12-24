# shellcheck shell=bash
SKIPUNZIP=1

# The only place where the original author name used to be readable on a
# running device was ro.unica.ota_url, which pointed at his OTA manifest.
# The manifest is dropped in target/c2q/config.sh (ROM_OTA_ENABLED=false),
# this patch adds the maintainer signature so the build identifies itself.

LOG "- Stamping the maintainer signature (ro.unica.author)"
SET_PROP "system" "ro.unica.author" "XqFeng"
EVAL "echo \"ro.unica.author u:object_r:build_prop:s0 exact string\" >> \"$WORK_DIR/system/system/etc/selinux/plat_property_contexts\""
