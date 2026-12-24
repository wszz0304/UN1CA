# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# The system side of this ROM is the SM-S9280 CHC firmware, but the CSC comes
# from the SM-N9860 TGY package, so the device reports
# ro.csc.countryiso_code=HK / ro.csc.country_code=Hong Kong.
#
# SecSetupWizard picks its step sequence from those two properties, inside
# Le7/f;->d(Landroid/content/Context;Z)Ljava/util/ArrayList; ("makeReplacedSequenceList"):
#
#       invoke-static {}, Le7/a;->d()Z      # country is CN / china ?
#       move-result v2
#       const v5, 0x7f030013                # array/sequence_list_usa_vanilla
#       if-eqz v2, :cond_0
#       const v2, 0x7f03000a                # array/sequence_list_chn_quick_start
#       goto/16 :goto_1
#   :cond_0
#       ...                                 # falls through to 0x7f030009 array/sequence_list
#
# Le7/a;->d()Z only accepts CN / china, so first boot ran the 14-step
# international list (alternative permission, navigation bar, home screen,
# keyboard, dark mode, notice, disclaimer, outro). That list has no welcome,
# language, Wi-Fi, date and time, SIM or account step at all, which is exactly
# what the device did: it jumped from the pre-action screen to the permission
# page and then to the launcher.
#
# Force v2 right before the branch. Two reasons for that anchor instead of the
# call itself:
# - Le7/a;->d()Z is referenced from 16 places (EULA, data connection, terms and
#   conditions, setup complete, ...), so flipping the helper globally would drag
#   every one of them onto the China branch.
# - "if-eqz v2, :cond_0" occurs exactly once in the method; "const v5, 0x7f030013"
#   and "invoke-static {}, Le7/a;->d()Z" both occur twice inside it.
#
# Revert by deleting this module.
LOG "- Forcing the China quick-start step sequence in SecSetupWizard"
SMALI_PATCH "system" "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk" \
    "smali/e7/f.smali" "replace" \
    'd(Landroid/content/Context;Z)Ljava/util/ArrayList;' \
    'if-eqz v2, :cond_0' \
    '    const/4 v2, 0x1\n\n    if-eqz v2, :cond_0' || return 1
