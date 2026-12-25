#!/usr/bin/env bash

# The merged ROM carries three different Android identities: system claims 17/37
# (from the SM-S9280 donor), product keeps the upstream SM8250 stock identity
# (16/36, y2qksx, S908E / b0qxxx fingerprint) and vendor/odm stay at the N9860
# base (11/30). Keep the product partition in line with the rest of the image so
# version gated code paths and diagnostics do not see a mix of API levels or a
# device that does not exist (SM-S908E).

SOURCE_SDK="$(GET_PROP "system" "ro.system.build.version.sdk")"
[ -n "$SOURCE_SDK" ] || SOURCE_SDK="$SOURCE_PLATFORM_SDK_VERSION"

SOURCE_RELEASE="$(GET_PROP "system" "ro.system.build.version.release")"
[ -n "$SOURCE_RELEASE" ] || SOURCE_RELEASE="$TARGET_PLATFORM_SDK_VERSION"

OLD_SDK="$(GET_PROP "product" "ro.product.build.version.sdk")"
OLD_RELEASE="$(GET_PROP "product" "ro.product.build.version.release")"

LOG "- Aligning product build version: ${OLD_RELEASE:-?}/${OLD_SDK:-?} -> $SOURCE_RELEASE/$SOURCE_SDK"

SET_PROP "product" "ro.product.build.version.release" "$SOURCE_RELEASE"
SET_PROP "product" "ro.product.build.version.release_or_codename" "$SOURCE_RELEASE"
SET_PROP "product" "ro.product.build.version.sdk" "$SOURCE_SDK"
SET_PROP "product" "ro.product.build.version.sdk_full" "$SOURCE_SDK.0"

# The product partition still carries the upstream SM8250 stock names (qssi /
# y2qksx) while vendor and odm say c2q / c2qzcx. Prefer the vendor values: the
# system partition answers qssi_64 for the device name, which is the generic AOSP
# value and does not match what the primary build fingerprint reports.
SOURCE_DEVICE="$(GET_PROP "vendor" "ro.product.vendor.device")"
SOURCE_NAME="$(GET_PROP "vendor" "ro.product.vendor.name")"
[ -n "$SOURCE_DEVICE" ] || SOURCE_DEVICE="$(GET_PROP "system" "ro.product.system.device")"
[ -n "$SOURCE_NAME" ] || SOURCE_NAME="$(GET_PROP "system" "ro.product.system.name")"

if [ -n "$SOURCE_DEVICE" ]; then
    SET_PROP "product" "ro.product.product.device" "$SOURCE_DEVICE"
fi
if [ -n "$SOURCE_NAME" ]; then
    SET_PROP "product" "ro.product.product.name" "$SOURCE_NAME"
fi

# The product fingerprint described an SM-S908E on Android 16 (b0qxxx / y2qksx),
# while the primary ro.build.fingerprint of this image reads
# samsung/c2qzcx/c2q:<release>/<system build id>/<system incremental>. Recompose
# the product one the same way so every partition agrees on the device. The model
# field itself stays owned by the model_info patch.
SOURCE_BUILD_ID="$(GET_PROP "system" "ro.system.build.id")"
SOURCE_INCREMENTAL="$(GET_PROP "system" "ro.system.build.version.incremental")"

if [ -n "$SOURCE_BUILD_ID" ] && [ -n "$SOURCE_INCREMENTAL" ] && \
        [ -n "$SOURCE_DEVICE" ] && [ -n "$SOURCE_NAME" ]; then
    OLD_FINGERPRINT="$(GET_PROP "product" "ro.product.build.fingerprint")"
    NEW_FINGERPRINT="samsung/$SOURCE_NAME/$SOURCE_DEVICE:$SOURCE_RELEASE/$SOURCE_BUILD_ID/$SOURCE_INCREMENTAL:user/release-keys"
    LOG "- Aligning product fingerprint: ${OLD_FINGERPRINT:-?} -> $NEW_FINGERPRINT"
    SET_PROP "product" "ro.product.build.fingerprint" "$NEW_FINGERPRINT"
else
    LOGE "System build id/incremental missing, product fingerprint left untouched"
fi

unset SOURCE_SDK SOURCE_RELEASE SOURCE_DEVICE SOURCE_NAME SOURCE_BUILD_ID \
    SOURCE_INCREMENTAL OLD_SDK OLD_RELEASE OLD_FINGERPRINT NEW_FINGERPRINT
