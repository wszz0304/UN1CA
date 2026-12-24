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

# Permission and preinstall declarations of the agents above. Leaving them in
# place only produces "package not found" noise during boot.
SYSTEM_DEBLOAT+="
system/etc/sysconfig/preinstalled-packages-com.samsung.android.dqagent.xml
system/etc/sysconfig/preinstalled-packages-com.samsung.android.knox.analytics.uploader.xml
system/etc/sysconfig/preinstalled-packages-com.sec.android.diagmonagent.xml
system/etc/sysconfig/preinstalled-packages-com.sec.android.soagent.xml
"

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
