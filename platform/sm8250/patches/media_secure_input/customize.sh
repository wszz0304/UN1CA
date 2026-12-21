# shellcheck shell=bash
# shellcheck disable=SC2034
SKIPUNZIP=1

[ "$SOURCE_PLATFORM_SDK_VERSION" -ge 37 ] || return 0

# MinsOS I-09 patcher is pinned to the S928N EZK1 libstagefright build.
# Our SM-S9280 donor differs, so a signature mismatch is non-fatal.
# shellcheck source=/dev/null
source "$MODPATH/secure_input.sh" || return 1
if ! PATCH_MEDIA_SECURE_INPUT "$WORK_DIR/system/system/lib64/libstagefright.so"; then
    echo "- libstagefright: secure OMX input patch skipped (donor ELF signature mismatch)"
fi
unset -f PATCH_MEDIA_SECURE_INPUT
return 0
