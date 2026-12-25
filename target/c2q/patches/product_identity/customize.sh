#!/usr/bin/env bash

# The merged ROM carries three different Android identities: system claims 17/37
# (from the SM-S9280 donor), product keeps the upstream SM8250 stock identity
# (16/36, y2qksx, S908E / b0qxxx fingerprint) and vendor/odm stay at the N9860
# base (11/30). Keep the product partition in line with the rest of the image so
# version gated code paths and diagnostics do not see a mix of API levels or a
# device that does not exist (SM-S908E).

SOURCE_SDK="$(GET_PROP "system" "ro.system.build.version.sdk")"
[ -n "$SOURCE_SDK" ] || SOURCE_SDK="$(GET_PROP "system" "ro.build.version.sdk")"
[ -n "$SOURCE_SDK" ] || SOURCE_SDK="$SOURCE_PLATFORM_SDK_VERSION"

SOURCE_RELEASE="$(GET_PROP "system" "ro.system.build.version.release")"
[ -n "$SOURCE_RELEASE" ] || SOURCE_RELEASE="$(GET_PROP "system" "ro.build.version.release")"

SOURCE_BUILD_ID="$(GET_PROP "system" "ro.system.build.id")"
[ -n "$SOURCE_BUILD_ID" ] || SOURCE_BUILD_ID="$(GET_PROP "system" "ro.build.id")"

SOURCE_INCREMENTAL="$(GET_PROP "system" "ro.system.build.version.incremental")"
[ -n "$SOURCE_INCREMENTAL" ] || SOURCE_INCREMENTAL="$(GET_PROP "system" "ro.build.version.incremental")"

SOURCE_BUILD_TYPE="$(GET_PROP "system" "ro.system.build.type")"
[ -n "$SOURCE_BUILD_TYPE" ] || SOURCE_BUILD_TYPE="$(GET_PROP "system" "ro.build.type")"

SOURCE_BUILD_TAGS="$(GET_PROP "system" "ro.system.build.tags")"
[ -n "$SOURCE_BUILD_TAGS" ] || SOURCE_BUILD_TAGS="$(GET_PROP "system" "ro.build.tags")"

OLD_SDK="$(GET_PROP "product" "ro.product.build.version.sdk")"
OLD_RELEASE="$(GET_PROP "product" "ro.product.build.version.release")"

LOG "- Aligning product build version: ${OLD_RELEASE:-?}/${OLD_SDK:-?} -> $SOURCE_RELEASE/$SOURCE_SDK"

if [ -n "$SOURCE_RELEASE" ]; then
    SET_PROP "product" "ro.product.build.version.release" "$SOURCE_RELEASE"
    SET_PROP "product" "ro.product.build.version.release_or_codename" "$SOURCE_RELEASE"
fi
if [ -n "$SOURCE_SDK" ]; then
    SET_PROP "product" "ro.product.build.version.sdk" "$SOURCE_SDK"
    SET_PROP "product" "ro.product.build.version.sdk_full" "$SOURCE_SDK.0"
fi
if [ -n "$SOURCE_BUILD_ID" ]; then
    SET_PROP "product" "ro.product.build.id" "$SOURCE_BUILD_ID"
fi
if [ -n "$SOURCE_INCREMENTAL" ]; then
    SET_PROP "product" "ro.product.build.version.incremental" "$SOURCE_INCREMENTAL"
fi
if [ -n "$SOURCE_BUILD_TYPE" ]; then
    SET_PROP "product" "ro.product.build.type" "$SOURCE_BUILD_TYPE"
fi
if [ -n "$SOURCE_BUILD_TAGS" ]; then
    SET_PROP "product" "ro.product.build.tags" "$SOURCE_BUILD_TAGS"
fi

# The product partition still carries the upstream SM8250 stock names (qssi /
# y2qksx) while vendor and odm say c2q / c2qzcx. Prefer the vendor values: the
# system partition answers qssi_64 for the device name, which is the generic AOSP
# value and does not match what the primary build fingerprint reports.
SOURCE_DEVICE="$(GET_PROP "vendor" "ro.product.vendor.device")"
SOURCE_NAME="$(GET_PROP "vendor" "ro.product.vendor.name")"
[ -n "$SOURCE_DEVICE" ] || SOURCE_DEVICE="$(GET_PROP "odm" "ro.product.odm.device")"
[ -n "$SOURCE_DEVICE" ] || SOURCE_DEVICE="$(GET_PROP "system" "ro.product.system.device")"
[ -n "$SOURCE_NAME" ] || SOURCE_NAME="$(GET_PROP "odm" "ro.product.odm.name")"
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
if [ -n "$SOURCE_BUILD_ID" ] && [ -n "$SOURCE_INCREMENTAL" ] && \
        [ -n "$SOURCE_DEVICE" ] && [ -n "$SOURCE_NAME" ] && [ -n "$SOURCE_RELEASE" ]; then
    OLD_FINGERPRINT="$(GET_PROP "product" "ro.product.build.fingerprint")"
    NEW_FINGERPRINT="samsung/$SOURCE_NAME/$SOURCE_DEVICE:$SOURCE_RELEASE/$SOURCE_BUILD_ID/$SOURCE_INCREMENTAL:user/release-keys"
    LOG "- Aligning product fingerprint: ${OLD_FINGERPRINT:-?} -> $NEW_FINGERPRINT"
    SET_PROP "product" "ro.product.build.fingerprint" "$NEW_FINGERPRINT"
else
    LOGE "System build id/incremental/device/name missing, product fingerprint left untouched"
fi

unset SOURCE_SDK SOURCE_RELEASE SOURCE_BUILD_ID SOURCE_INCREMENTAL SOURCE_BUILD_TYPE \
    SOURCE_BUILD_TAGS SOURCE_DEVICE SOURCE_NAME OLD_SDK OLD_RELEASE OLD_FINGERPRINT \
    NEW_FINGERPRINT
