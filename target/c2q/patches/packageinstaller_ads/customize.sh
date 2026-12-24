# shellcheck shell=bash
SKIPUNZIP=1

# The CHC package installer bundles a "safe download" recommender: after an
# install finishes, InstallSuccessFragment asks the Pengtai ad service
# (https://adx.ad-survey.com/) for related app suggestions and renders them in
# RecommendAdView. res/values/strings.xml documents the same flow under
# trust_download_licence, including the OAID/ANDROID_ID + package name upload to
# 北京鹏泰互动科技有限公司, and the placement is driven by the "Show Ads" event
# emitted right before setData().
#
# Null out setData() so the list can never reach the view, and pin the slot to
# gone in the layout so the empty view does not shift the success page either.
LOG "- Disabling the CHC package installer ad slot"
SMALI_PATCH "system" "system/priv-app/PackageInstaller_CHN/PackageInstaller_CHN.apk" \
    "smali/com/samsung/android/packageinstaller/chinafeature/ui/RecommendAdView.smali" "null" \
    'setData(Ljava/util/List;)V'

PKGINST_APKTOOL="$APKTOOL_DIR/system/priv-app/PackageInstaller_CHN/PackageInstaller_CHN.apk"
if [ -f "$PKGINST_APKTOOL/res/layout/fragment_install_success.xml" ]; then
    LOG "- Hiding RecommendAdView in fragment_install_success.xml"
    EVAL "sed -i 's|android:id=\"@id/view_recommend\"|android:id=\"@id/view_recommend\" android:visibility=\"gone\"|' \"$PKGINST_APKTOOL/res/layout/fragment_install_success.xml\""
fi
unset PKGINST_APKTOOL
