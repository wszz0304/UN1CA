# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# The sm8250 vendor patch replaces /vendor/etc/vintf/manifest.xml with its
# generic copy, which only declares vendor.qti.hardware.soter. The N9860 CHC
# vendor HALs vendor.samsung.hardware.soter@3.0 and vendor.samsung.hardware.ifaa@1.0
# then fail their VINTF check ("must be in VINTF manifest in order to register/get")
# and init restarts them every ~5 s. This is the same fragment validated by the
# 117_vintf补声明 KSU module on the TGY line (Soter/IFAA both become running).
VINTF_DIR="$WORK_DIR/vendor/etc/vintf/manifest"
VINTF_FILE="$VINTF_DIR/50-samsung-ifaa-soter.xml"
if [ ! -f "$WORK_DIR/vendor/etc/vintf/manifest.xml" ]; then
    ABORT "vendor manifest.xml not found; the vendor partition layout changed"
fi
if grep -q '<name>vendor.samsung.hardware.soter</name>' "$WORK_DIR/vendor/etc/vintf/manifest.xml"; then
    LOG "- Soter already declared in vendor manifest.xml, skipping the fragment"
else
    LOG "- Adding the Samsung Soter/IFAA VINTF manifest fragment"
    mkdir -p "$VINTF_DIR" || return 1
    cat > "$VINTF_FILE" <<'XML'
<manifest version="1.0" type="device">
    <hal format="hidl">
        <name>vendor.samsung.hardware.ifaa</name>
        <transport>hwbinder</transport>
        <version>1.0</version>
        <interface>
            <name>ISehIfaa</name>
            <instance>default</instance>
        </interface>
    </hal>
    <hal format="hidl">
        <name>vendor.samsung.hardware.soter</name>
        <transport>hwbinder</transport>
        <version>3.0</version>
        <interface>
            <name>ISehSoter</name>
            <instance>default</instance>
        </interface>
    </hal>
</manifest>
XML
    SET_METADATA "vendor" "etc/vintf/manifest/50-samsung-ifaa-soter.xml" 0 0 644 "u:object_r:vendor_configs_file:s0" || return 1
fi
unset VINTF_DIR VINTF_FILE
