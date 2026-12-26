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

# The China firmware refuses to run the setup wizard without a SIM card:
#
#   Le7/q;->s(Landroid/content/Context;)Z returns true when
#   TelephonyManager.getSimState() is SIM_STATE_ABSENT (1) or UNKNOWN (0),
#   i.e. it really answers "is there no SIM".
#
# Two call sites turn that answer into a hard stop, both in the intro language
# page's next handler (Ll6/s;.smali):
#   - SIM absent -> dialog 0x7f12018b / toast 0x7f1200f6
#     ("Insert SIM card to use setup wizard.") and return, so the wizard never
#     advances.
#   - the JIG fallback path shows 0x7f12018f ("Insert a USIM card to activate
#     your phone.") for the same root cause.
#
# Forcing the helper to answer "SIM present" removes every one of those stops
# with a single patch. Side effects are limited to the wizard's own step-skip
# logic (Le7/f, SecSetupWizardActivity#e): SIM-dependent steps are then treated
# as "SIM present", which is what a China wizard expects anyway.
#
# Revert by deleting the SMALI_PATCH below.
LOG "- Removing the SIM-card requirement from SecSetupWizard"
SMALI_PATCH "system" "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk" \
    "smali/e7/q.smali" "return" \
    's(Landroid/content/Context;)Z' \
    'false' || return 1

# The wizard writes its own completion flags twice: once when the flow really
# finishes, and once from its BOOT_COMPLETED receiver, which decides "the
# wizard is already done" whenever the HOME query below finds no activity of
# this package:
#
#   invoke-static {p1}, Le7/q;->m(Landroid/content/Context;)Z   # isAdminUser
#   if-eqz p1, :cond_f
#   queryIntentActivities(MAIN + HOME + DEFAULT, MATCH_DEFAULT_ONLY)
#   move p2, 0x1                                                # assume done
#   ... loop: activityInfo.name contains "com.sec.android.app.SecSetupWizard" -> p2 = 0
#   if-eqz p2, :cond_f                                          # p2 == 0 -> keep going
#   -> writes user_setup_complete=1, samsung_eula_agree=1, device_provisioned=1
#
# On this port the query misses (the activity is disabled by the previous run
# or the boot broadcast arrives before the package is usable), so first boot
# gets its flags written ~25s after boot with zero user input and the wizard
# finishes itself immediately. Device log:
#   [suw] isAllSetupWizardDone : ret=true
#   [suw] set user_setup_complete 1 by receiver
#   [suw] set samsung_eula_agree 1 by receiver
#   [suw] set device_provisioned 1 by receiver
#
# Replace the "assume done" branch with an unconditional jump to the method
# tail, so the receiver never writes the flags. The real completion path (the
# flow reaching its last step) still sets them.
#
# Revert by deleting the SMALI_PATCH below.
LOG "- Stopping the setup wizard receiver from writing the completion flags"
SMALI_PATCH "system" "system/priv-app/SecSetupWizard_Global/SecSetupWizard_Global.apk" \
    "smali/com/sec/android/app/SecSetupWizard/SecSetupWizardIntentReceiver.smali" "replace" \
    'onReceive(Landroid/content/Context;Landroid/content/Intent;)V' \
    'if-eqz p2, :cond_f' \
    'goto :cond_f' || return 1
