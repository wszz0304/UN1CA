LOG "- Hiding Google Nearby Share from the share sheet"
ADD_TO_WORK_DIR "$MODPATH" "system" "system/etc/sysconfig/c2q-share-cleanup.xml" 0 0 644 "u:object_r:system_file:s0"

unset MODPATH
