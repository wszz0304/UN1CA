KERNEL_TAG="c2q-20261221"
KERNEL_ZIP="not-ksu-20261221-1a5698ad-c2q.zip"

# XqFeng: the kernel is built from source with scripts/build_kernel_vm.sh and the
# packages land in KERNEL_LOCAL_DIR. The newest one wins over the author's release,
# so upgrading the kernel means recompiling rather than waiting for a download.
# Point KERNEL_LOCAL_DIR somewhere empty to fall back to the author's prebuilt zip.
KERNEL_LOCAL_DIR="${KERNEL_LOCAL_DIR:-/media/psf/ROMWork/c2q/kernel}"
if [ -z "${SM8250_OVERSEAS_KERNEL_ZIP:-}" ] && [ -d "$KERNEL_LOCAL_DIR" ]; then
    SM8250_OVERSEAS_KERNEL_ZIP="$(ls -1t "$KERNEL_LOCAL_DIR"/*-c2q.zip 2>/dev/null | head -n 1 || true)"
fi
if [ -n "${SM8250_OVERSEAS_KERNEL_ZIP:-}" ]; then
    [ -s "$SM8250_OVERSEAS_KERNEL_ZIP" ] || ABORT "Self-built kernel ZIP not found: $SM8250_OVERSEAS_KERNEL_ZIP"
    LOG "- Using self-built kernel $(basename "$SM8250_OVERSEAS_KERNEL_ZIP")"
fi

LOG_STEP_IN "- Repacking not_kernel ($KERNEL_TAG)"
mkdir -p "$TMP_DIR" "$WORK_DIR/kernel"
KERNEL_TMP="$(mktemp -d "$TMP_DIR/kernel-c2q.XXXXXX")"

# The target firmware boot.img is already in the work dir (COPY_TARGET_KERNEL):
# keep its header and ramdisk, replace only the kernel and DTB.
if [ ! -s "$WORK_DIR/kernel/boot.img" ]; then
    ABORT "Target firmware boot.img not found in $WORK_DIR/kernel"
fi
source "$SRC_DIR/platform/sm8250/overseas/kernel_payload.sh" || return 1

LOG "- Extracting the boot image"
EVAL "unpack_bootimg --boot_img \"$WORK_DIR/kernel/boot.img\" --out \"$KERNEL_TMP/out\" --format mkbootimg -0 > \"$KERNEL_TMP/mkbootimg.args\"" || return 1
KERNEL_ARGS=()
while IFS= read -r -d '' KERNEL_ARG; do
    KERNEL_ARGS+=("$KERNEL_ARG")
done < "$KERNEL_TMP/mkbootimg.args"
if [ ! -s "$KERNEL_TMP/out/kernel" ] || [ ! -s "$KERNEL_TMP/out/dtb" ]; then
    ABORT "Failed to extract the kernel and DTB from boot.img"
fi

LOG "- Replacing the kernel, DTB and DTBO from $KERNEL_ZIP"
EVAL "unzip -p \"$KERNEL_TMP/kernel.zip\" Image > \"$KERNEL_TMP/out/kernel\"" || return 1
EVAL "unzip -p \"$KERNEL_TMP/kernel.zip\" dtb > \"$KERNEL_TMP/out/dtb\"" || return 1
EVAL "unzip -p \"$KERNEL_TMP/kernel.zip\" dtbo.img > \"$KERNEL_TMP/dtbo.img\"" || return 1
for IMG in out/kernel out/dtb dtbo.img; do
    if [ ! -s "$KERNEL_TMP/$IMG" ]; then
        ABORT "Missing or empty kernel payload: $IMG"
    fi
done

# XqFeng: the prebuilt Image carries "4.19.331-notkernel-GoRhanHee" as its UTS_RELEASE,
# which is exactly what Settings > About phone > Kernel version shows on a running device.
# Rewrite the author part in place, keeping the byte length (NUL padded) so no offset moves.
python3 - "$KERNEL_TMP/out/kernel" <<'PY' || return 1
import sys

path = sys.argv[1]
old = b"GoRhanHee"
new = b"XqFeng"
with open(path, "r+b") as f:
    data = f.read()
    hits = data.count(old)
    if not hits:
        print("  ! kernel localversion has no author tag, left untouched")
        sys.exit(0)
    f.seek(0)
    f.write(data.replace(old, new + b"\x00" * (len(old) - len(new))))
print("  - kernel localversion author rewritten in %d place(s)" % hits)
PY

# XqFeng: KernelSU's allow_shell module parameter is false on a release kernel, so
# `adb shell su` is denied until com.android.shell is added to the KSU allowlist.
# Pass allow_shell=1 on the kernel command line so shell root works from the
# first boot (the module parameter is parsed for built-in KernelSU as well).
_KERNEL_CMDLINE_SET=0
for _KERNEL_I in "${!KERNEL_ARGS[@]}"; do
    if [ "${KERNEL_ARGS[$_KERNEL_I]}" = "--cmdline" ]; then
        KERNEL_ARGS[$((_KERNEL_I + 1))]="${KERNEL_ARGS[$((_KERNEL_I + 1))]} allow_shell=1 kernelsu.allow_shell=1"
        _KERNEL_CMDLINE_SET=1
    fi
done
if [ "$_KERNEL_CMDLINE_SET" != "1" ]; then
    KERNEL_ARGS+=("--cmdline" "allow_shell=1 kernelsu.allow_shell=1")
fi
unset _KERNEL_CMDLINE_SET _KERNEL_I

LOG "- Repacking boot.img"
printf -v KERNEL_COMMAND '%q ' mkbootimg "${KERNEL_ARGS[@]}" -o "$KERNEL_TMP/new-boot.img"
EVAL "$KERNEL_COMMAND" || return 1
echo -n "SEANDROIDENFORCE" >> "$KERNEL_TMP/new-boot.img"
if [ "$(wc -c < "$KERNEL_TMP/new-boot.img")" -gt "$TARGET_BOOT_PARTITION_SIZE" ]; then
    ABORT "boot.img exceeds the target boot partition size"
fi
if [ "$(wc -c < "$KERNEL_TMP/dtbo.img")" -gt "$TARGET_DTBO_PARTITION_SIZE" ]; then
    ABORT "dtbo.img exceeds the target DTBO partition size"
fi
EVAL "mv -f \"$KERNEL_TMP/new-boot.img\" \"$WORK_DIR/kernel/boot.img\"" || return 1
EVAL "mv -f \"$KERNEL_TMP/dtbo.img\" \"$WORK_DIR/kernel/dtbo.img\"" || return 1
EVAL "rm -rf \"$KERNEL_TMP\""

unset KERNEL_TAG KERNEL_ZIP KERNEL_TMP
unset KERNEL_ARGS KERNEL_ARG KERNEL_COMMAND IMG
LOG_STEP_OUT
