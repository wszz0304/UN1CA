# Enable Power off lock feature
SMALI_PATCH "system" "system/framework/framework.jar" \
    "smali_classes6/com/samsung/android/globalactions/util/SystemPropertiesWrapper.smali" "return" \
    'isBrazilianCountryISO()Z' 'true'
SMALI_PATCH "system_ext" "priv-app/SystemUI/SystemUI.apk" \
    "smali/com/android/systemui/bixby2/controller/DeviceController.smali" "return" \
    'isSupportPowerOffLock()Z' 'true'

# Android 17 no longer ships this legacy dashboard controller.
if [ "$SOURCE_PLATFORM_SDK_VERSION" -lt 37 ]; then
    # Hide Remote management tile in Settings app
    SMALI_PATCH "system" "system/priv-app/SecSettings/SecSettings.apk" \
        "smali_classes4/com/samsung/android/settings/homepage/TopLevelRemoteSupportPreferenceController.smali" "return" \
        'getAvailabilityStatus()I' '3'
fi

# XqFeng: neither TGY nor the CHC OMC image carries
# CscFeature_Contact_ShowLocalInfoDuringDial (the CHC one is an encrypted optics
# blob we cannot edit), so the dialer hides the number attribution line while
# typing. Force the getter to true; the data itself comes from the bundled
# Tencent-backed NumberLocationModel that ships inside SamsungDialer.
SMALI_PATCH "system" "system/priv-app/SamsungDialer/SamsungDialer.apk" \
    "smali/com/samsung/android/dialtacts/util/CscFeatureUtil.smali" "return" \
    'getShowLocalInfoDuringDial()Z' 'true'
