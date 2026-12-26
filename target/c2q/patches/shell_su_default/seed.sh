#!/system/bin/sh
# XqFeng: seed the KernelSU allowlist with the shell grant on the first boot only.
# Never overwrite an existing allowlist: grants made in the manager must survive.
A=/data/adb/ksu/.allowlist
if [ ! -f "$A" ]; then
    mkdir -p /data/adb/ksu
    chmod 0700 /data/adb/ksu
    cp /system/etc/ksu/.allowlist "$A"
    chmod 0600 "$A"
fi
exit 0
