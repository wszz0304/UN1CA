# Copyright (c) 2026 XqFeng
# SPDX-License-Identifier: GPL-3.0-or-later

# Telemetry shipped by the CHC (mainland China) donor.
#
# The upstream list in unica/debloat.sh removes DeviceQualityAgent36,
# DiagMonAgent95 and SOAgent76, which are the directory names of older
# firmware. The CHC AP of S9280ZCU6EZK5 carries the next generation of the
# same agents (DeviceQualityAgent38, DiagMonAgent97, SOAgent77), so nothing
# was actually stripped. The names below are matched against this donor.
#
# Evidence for every entry (manifest permissions and components) is collected
# in ROM-Work/c2q/124_国行遥测与解包_20261224/遥测清单.md.

# Tier 1: dedicated diagnostics and analytics agents, no user facing feature.
SYSTEM_DEBLOAT+="
system/priv-app/DeviceQualityAgent38
system/priv-app/DiagMonAgent97
system/priv-app/SOAgent77
system/priv-app/knoxanalyticsagent
"

# Samsung TTS voices: the CHC donor ships en_US, zh_CN, zh_TW and zh_HK packs.
# The Cantonese (zh_HK) pack is the one to drop for a Simplified Chinese + English
# setup; the remaining voices stay untouched.
SYSTEM_DEBLOAT+="
system/app/SamsungTTSVoice_zh_HK_f00
"

# Permission and preinstall declarations of the agents above. Leaving them in
# place only produces "package not found" noise during boot.
SYSTEM_DEBLOAT+="
system/etc/sysconfig/preinstalled-packages-com.samsung.android.dqagent.xml
system/etc/sysconfig/preinstalled-packages-com.samsung.android.knox.analytics.uploader.xml
system/etc/sysconfig/preinstalled-packages-com.sec.android.diagmonagent.xml
system/etc/sysconfig/preinstalled-packages-com.sec.android.soagent.xml
"

# com.mobiletools.systemhelper: the preinstalled "system helper" of the CHC build. It bundles
# the Baidu location SDK (liblocSDK8b.so / libindoor.so, loc.map.baidu.com and
# ofloc.map.baidu.com endpoints) and reports to the China Unicom device-management endpoint
# http://dm.wo.com.cn. The manifest asks for background location, precise and privileged phone
# state, package usage stats, QUERY_ALL_PACKAGES and INTERNET, and it registers receivers for
# boot, SIM state, connectivity and signal info; the smali carries netstats, usagestats,
# upload_ssid_switch and ofl_statistics.db. Nothing user facing depends on it.
# Note: the similarly named com.qualcomm.qti.services.systemhelper is a different thing and is
# not touched here. platform/sm8250/debloat.sh (line 73) already drops it upstream, and that has
# been the case for every main-Cn build so far, with fingerprint enrolment/unlock and payment
# verified working on the device. Its HAL stub vendor.qti.hardware.systemhelper@1.0.so stays in
# vendor/system_ext, so nothing breaks at load time. Drop line 73 from platform/sm8250/debloat.sh
# if that service ever needs to come back.
# Baidu fused location provider. The framework resolves the fused provider to
# com.android.location.fused and the network provider to com.sec.clocationservice
# (dumpsys location on the running build), and no process of
# com.baidu.location.fused ever starts, so the apk only adds a privileged package
# that can reach loc.map.baidu.com. Samsung's own NSFusedLocation_v6.0 is kept:
# its process does run on the live build and CLocationService leans on it.
SYSTEM_DEBLOAT+="
system/priv-app/FusedLocation_Baidu
system/etc/permissions/privapp-permissions-com.baidu.location.fused.xml
"

SYSTEM_DEBLOAT+="
system/priv-app/SystemHelper
system/etc/permissions/privapp-permissions-com.mobiletools.systemhelper.xml
system/etc/default-permissions/default-permissions-com.mobiletools.systemhelper.xml
"

# allowed-system-preload-apps.xml and irremovable_list.txt are shared with hundreds of other
# packages, so remove only the single line each instead of dropping the whole file. This file is
# sourced before the deletion pass, so the edits land before the package disappears.
for CHC_SYSHELPER_LIST in \
    "$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml" \
    "$WORK_DIR/system/system/etc/irremovable_list.txt"; do
    if [ -f "$CHC_SYSHELPER_LIST" ]; then
        sed -i '/com\.mobiletools\.systemhelper/d' "$CHC_SYSHELPER_LIST"
    fi
done
unset CHC_SYSHELPER_LIST

# Minor mode (CHC only). MinorMode is the mainland-China "minor mode" service:
# it enforces parental controls, password delegation and device suspend, and it
# registers a Bixby punch-out activity. KidsHome_Installer is the stub that pulls
# Samsung Kids Home. Neither has a TGY counterpart. Settings reaches them through
# SettingsLib/MinorModeUtils, whose isMinormodeInstalled() hides the entry points
# once the package is gone, so no Settings patch is needed.
# Evidence: ROM-Work/c2q/124_国行遥测与解包_20261224 (apps_index.tsv,
# system/priv-app/MinorMode and system/app/KidsHome_Installer).
SYSTEM_DEBLOAT+="
system/priv-app/MinorMode
system/app/KidsHome_Installer
system/etc/permissions/privapp-permissions-com.samsung.android.minormode.xml
system/etc/permissions/signature-permissions-com.samsung.android.minormode.xml
system/etc/permissions/signature-permissions-com.sec.android.app.kidshome.xml
system/etc/sysconfig/minormode.xml
"

# The rest of the references sit in files shared with hundreds of other packages,
# so drop only the single lines that mention the three minor-mode packages.
for MINOR_MODE_LIST in \
    "$WORK_DIR/system/system/etc/sysconfig/allowed-system-preload-apps.xml" \
    "$WORK_DIR/system/system/etc/sysconfig/safe-mode-allow-list.xml" \
    "$WORK_DIR/system/system/etc/sysconfig/samsungsmartsuggestions.xml" \
    "$WORK_DIR/system/system/etc/deviceidle/reviewed_allowlist.xml" \
    "$WORK_DIR/system/system/etc/irremovable_list.txt"; do
    if [ -f "$MINOR_MODE_LIST" ]; then
        sed -i '/com\.samsung\.android\.minormode/d; /com\.samsung\.android\.kidsinstaller/d; /com\.sec\.android\.app\.kidshome/d' "$MINOR_MODE_LIST"
    fi
done
unset MINOR_MODE_LIST

# Tier 2: keep disabled by default, uncomment if wanted.
# - SmartManager_v6_DeviceSecurity_CN: Chinese device security scanner, backed
#   by the Tencent engine (com.samsung.android.sm.devicesecurity.tcm).
# - PushServiceCN: Samsung China push channel.
# - RubinVersion38 (Customization Service): usage pattern collection, but the
#   routines and suggestions features are built on top of it.
# SYSTEM_DEBLOAT+="
# system/app/SmartManager_v6_DeviceSecurity_CN
# system/priv-app/PushServiceCN
# system/priv-app/RubinVersion38
# system/priv-app/SCPMAgent
# "

# Preload apps.
#
# unica/debloat.sh drops the whole system/preload tree ("PDP apps"), which is
# correct for the donor stubs but also wipes everything the c2q patches have
# just written there: Samsung Notes, Samsung Weather and CarLife+ all go through
# preload and are copied into WORK_DIR during the device patch stage, i.e. before
# this file is sourced. Confirmed on the 20261225 build: build_cn13.log printed
# "- Adding Samsung Notes to preload apps" and "- Adding Samsung Weather to
# preload apps", yet the finished image only carried BakaSU and SBrowser, the two
# entries unica/mods/preload recreates after the debloat pass.
#
# Drop the blanket rule and delete the donor stubs one by one instead. Everything
# we ship therefore survives, and unica/mods/preload still walks the directory
# afterwards to stamp fs_config metadata and register the packages in
# vpl_apks_count_list.txt.
SYSTEM_DEBLOAT="$(grep -vx 'system/preload' <<< "$SYSTEM_DEBLOAT")"
SYSTEM_DEBLOAT+="
system/preload/CustomizedSogouIME
system/preload/GoogleCalendarSyncAdapter
system/preload/PhotoEditor_AIFull
system/preload/SamsungMagnifier3
system/preload/SamsungPayStub
system/preload/SAssistant_downloadable
system/preload/SearchWidgetAPP
system/preload/SmartSwitchAgent
system/preload/SmartSwitchStub
system/preload/ThemeStore
system/preload/VideoEditorLite_Dream_N
system/preload/VideoTrimmer
system/preload/VisionIntelligence3.7
"

# SamsungWeather needs a narrower rule: the donor keeps it in the flat
# SamsungWeather/SamsungWeather.apk form while the weather patch adds the
# <package>==/base.apk layout the current preload mechanism expects. Delete only
# the donor apk so both do not fight over com.sec.android.daemonapp.
SYSTEM_DEBLOAT+="
system/preload/SamsungWeather/SamsungWeather.apk
"


# The calendar patch adds GoogleCalendarSyncAdapter in the pkg== preload layout;
# the upstream debloat entry for the whole directory would delete it again
# (build 20261226-1939: added at log 1423, deleted at 2150). Only remove the
# donor's flat preload stub, like SamsungWeather above.
SYSTEM_DEBLOAT+="
system/preload/GoogleCalendarSyncAdapter/GoogleCalendarSyncAdapter.apk
"
