# shellcheck shell=bash
SKIPUNZIP=1

# XqFeng 2026-12-23: 卫星（NTN）子系统入口短路。
#
# 交接单：ROM-Work/c2q/123_卫星代码裁剪_20261223/README.md
# 基线  ：telephony-common.jar 7,171,273 B
#         sha256 8f5eb4ddd940e79fa1666f7c72b48fe3f3e39d3f8be477f7c66889aece374873
#
# 本机无 NTN 硬件、港版 CSC 无卫星配置，卫星子系统永远处于「半初始化」
# （mSatelliteSessionController / mSatellitePhone 恒为 null），却仍被
# ServiceStateTracker / RadioOnStateListener 按正常流程驱动，每次 ServiceState
# 变化刷 17 行 E：
#   E SatelliteController: registerForSatelliteModemStateChanged: mSatelliteSessionController is not initialized yet
#   E SatelliteController: unregisterForModemStateChanged: mSatelliteSessionController is not initialized yet
#   E SatelliteController: notifyNtnEligibility: mSatellitePhone is null
#
# 三处入口直接短路，不动蜂窝 / IMS / 短信 / 紧急呼叫。
#
# ⚠️ registerForSatelliteModemStateChanged 必须返回 6（= 原
#    mSatelliteSessionController == null 分支的返回码）。返回 0 会让调用方认为
#    注册成功，随后等一个永不到来的回调。
# ⚠️ 本类另有一个同名的无参重载 registerForSatelliteModemStateChanged()V，
#    所以签名必须写全，不能只写方法名。

LOG "- Trimming satellite (NTN) subsystem entry points"

SMALI_PATCH "system" "system/framework/telephony-common.jar" \
    "smali/com/android/internal/telephony/satellite/SatelliteController.smali" \
    "return" \
    "registerForSatelliteModemStateChanged(Landroid/telephony/satellite/ISatelliteModemStateCallback;)I" \
    "6" || exit 1

SMALI_PATCH "system" "system/framework/telephony-common.jar" \
    "smali/com/android/internal/telephony/satellite/SatelliteController.smali" \
    "null" \
    "unregisterForModemStateChanged(Landroid/telephony/satellite/ISatelliteModemStateCallback;)V" || exit 1

SMALI_PATCH "system" "system/framework/telephony-common.jar" \
    "smali/com/android/internal/telephony/satellite/SatelliteController.smali" \
    "null" \
    "updateLastNotifiedNtnEligibilityAndNotify(Z)V" || exit 1
