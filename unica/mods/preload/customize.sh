BAKASU_MANAGER_APK="https://github.com/GoRhanHee-World/BakaSU-Manager/releases/download/v1.0.0_35350/BakaSU_v1.0.0_35350-arm64-v8a-release.apk"
# https://github.com/tiann/KernelSU/issues/886
APK_PATH="system/preload/BakaSU/com.resukisu.resukisu-mesa==/base.apk"

LOG "- Adding BakaSU Manager v1.0.0 (35350) to preload apps"
mkdir -p "$WORK_DIR/system/$(dirname "$APK_PATH")"
# XqFeng: the cache must carry a version tag, otherwise a stale apk is copied in
# silently (2026-12-22: the log said 35348 while a 35309 file was packaged).
# Keep the tag in sync with BAKASU_MANAGER_APK, otherwise upstream bumps the URL
# and the build keeps using the cached older manager.
BAKASU_TAG="ksu_35350"
if [ -s "$SRC_DIR/cache/bakasu.apk" ] && \
        [ "$(cat "$SRC_DIR/cache/bakasu.tag" 2>/dev/null)" = "$BAKASU_TAG" ]; then
    LOG "- Using cached BakaSU Manager ($BAKASU_TAG)"
    cp -f "$SRC_DIR/cache/bakasu.apk" "$WORK_DIR/system/$APK_PATH" || return 1
else
    LOG "- Downloading BakaSU Manager ($BAKASU_TAG)"
    DOWNLOAD_FILE "$BAKASU_MANAGER_APK" "$WORK_DIR/system/$APK_PATH" || return 1
    # XqFeng: the cache directory may not exist (fresh clone, cleaned work
    # tree), and an unguarded redirect aborts the whole build. Create it and
    # keep the download around so the next build skips the network.
    mkdir -p "$SRC_DIR/cache"
    cp -f "$WORK_DIR/system/$APK_PATH" "$SRC_DIR/cache/bakasu.apk" 2>/dev/null
    printf '%s\n' "$BAKASU_TAG" > "$SRC_DIR/cache/bakasu.tag"
fi

# Samsung Internet Browser
# https://play.google.com/store/apps/details?id=com.sec.android.app.sbrowser
LOG "- Using Galaxy S26 Samsung Internet app"

PRELOAD_APK_LIST="$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
touch "$PRELOAD_APK_LIST" || return 1

# XqFeng: the debloat stage runs before the mods and may remove single preload
# apps, which would leave entries behind that point at files which no longer
# exist. Prune those first, then append whatever is really in the tree.
if [ -s "$PRELOAD_APK_LIST" ]; then
    PRELOAD_PRUNED="$(mktemp)"
    while IFS= read -r i; do
        case "$i" in
            /system/preload/*)
                if [ ! -f "$WORK_DIR/system$i" ]; then
                    LOG "- Dropping stale preload entry \"${i//\//}\""
                    continue
                fi
                ;;
        esac
        printf '%s\n' "$i"
    done < "$PRELOAD_APK_LIST" > "$PRELOAD_PRUNED"
    mv -f "$PRELOAD_PRUNED" "$PRELOAD_APK_LIST" || return 1
    unset PRELOAD_PRUNED
fi

while IFS= read -r i; do
    i="${i//$WORK_DIR\/system\//}"

    if [ -d "$WORK_DIR/system/$i" ]; then
        SET_METADATA "system" "$i" 0 0 755 "u:object_r:system_file:s0" || return 1
    else
        SET_METADATA "system" "$i" 0 0 644 "u:object_r:system_file:s0" || return 1
    fi

    if [[ "$i" == *".apk" ]] && \
            ! grep -qFx "/$i" "$PRELOAD_APK_LIST"; then
        LOG "- Adding \"$i\" to /system/system/etc/vpl_apks_count_list.txt"
        printf '/%s\n' "$i" >> "$PRELOAD_APK_LIST" || return 1
    fi
done <<< "$(find "$WORK_DIR/system/system/preload")"

unset BAKASU_MANAGER_APK APK_PATH PRELOAD_APK_LIST
