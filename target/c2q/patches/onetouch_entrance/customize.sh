# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng: OneTouch's dynamic Settings provider (OtchDynamicSettingProvider) sets
# the collection_setting / one_touch_setting entries Visible only when
# CoreRune.FW_SUPPORT_ONE_TOUCH is true. CoreRune reads
# ro.otch.support.entrance == "true"; the port leaves that property unset, so
# the provider returned isVisible=false and Settings removed both entries from
# Advanced features (observed in SecDynamicFragment DynamicMenuData logs).
LOG "- Enabling the OneTouch (智能拖放 / 智能收藏) Advanced-features entries"
SET_PROP "product" "ro.otch.support.entrance" "true"
