#!/usr/bin/env bash

# The merged ROM carries three different Android identities: system claims 17/37
# (from the SM-S9280 donor), product keeps the upstream SM8250 stock identity
# (16/36, y2qksx/A16 fingerprint) and vendor/odm stay at the N9860 base (11/30).
# Keep the product partition's build version in line with the system image so
# version gated code paths and diagnostics do not see a mix of API levels.
# The fingerprint and model fields are intentionally left untouched.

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
# y2qksx) while system, vendor and odm all say c2q / c2qzcx. Keep the device and
# name fields in line with the system partition. The model field is owned by the
# model_info patch and is not touched here.
SOURCE_DEVICE="$(GET_PROP "system" "ro.product.system.device")"
SOURCE_NAME="$(GET_PROP "system" "ro.product.system.name")"

if [ -n "$SOURCE_DEVICE" ]; then
    SET_PROP "product" "ro.product.product.device" "$SOURCE_DEVICE"
fi
if [ -n "$SOURCE_NAME" ]; then
    SET_PROP "product" "ro.product.product.name" "$SOURCE_NAME"
fi

unset SOURCE_SDK SOURCE_RELEASE SOURCE_DEVICE SOURCE_NAME OLD_SDK OLD_RELEASE
