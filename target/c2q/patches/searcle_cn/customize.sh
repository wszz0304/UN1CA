# shellcheck shell=bash
SKIPUNZIP=1

# Long pressing the navigation handle runs SystemUI's SearcleManager. Two
# BasicRune flags decide what it launches (SystemUI.apk, smali/com/android/
# systemui/BasicRune.smali):
#
#   SUPPORT_SEARCLE     = (ro.com.google.cdb.spa1 == "bsxasm1")
#   SUPPORT_BIXBY_TOUCH = (ro.bbt.support.circle2search == "true")
#
# The S9280 donor product props advertise the Google implementation
# (ro.com.google.cdb.spa1=bsxasm1) but ship no Google app, so SearcleManager
# takes the Google branch, finds no provider and only shows
# searcle_can_not_open_google_app_is_disabled ("To use Circle to Search, first
# enable the Google app"). ro.bbt.support.circle2search is not set at all, so
# the Bixby Touch branch is never reachable either.
#
# SearcleManager.isSupportBixbyTouch() is SUPPORT_BIXBY_TOUCH &&
# !isCNSupportCTS(), and isCNSupportCTS() only reads the secure setting
# cn_support_circe_to_search (unset here, so 0). Dropping the Google SPA id and
# advertising Bixby Touch therefore routes the long press to
# com.samsung.android.bixbytouch (TouchToSearch.apk, shipped in this build),
# which is what CN firmware uses. The secure key touch_and_hold_to_search stays
# at its default 1, so the long press keeps working.
LOG "- Routing the navigation bar long press to Bixby Touch instead of the Google app"
SET_PROP "product" "ro.com.google.cdb.spa1" "none"
SET_PROP "product" "ro.bbt.support.circle2search" "true"
