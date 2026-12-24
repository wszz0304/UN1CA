# shellcheck shell=bash
# shellcheck disable=SC2034
SKIPUNZIP=1

[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ] || return 0

# MinsOS I-172. Original patcher matches the S928N EZK1 / S948N BZK1 ELF only.
# Our SM-S9280 donor ships a different build, so treat a signature mismatch as
# non-fatal (patch skipped, logged) instead of aborting the whole ROM build.
# shellcheck source=/dev/null
source "$MODPATH/drm_secure_decoder.sh" || return 1
if ! PATCH_DRM_SECURE_DECODER "$WORK_DIR/system/system/lib64/libmediadrm.so"; then
    echo "- libmediadrm: secure decoder fallback skipped (donor ELF signature mismatch)"
fi
unset -f PATCH_DRM_SECURE_DECODER
return 0
