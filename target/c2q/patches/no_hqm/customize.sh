# shellcheck shell=bash
# Read by apply_modules.sh before sourcing this file.
# shellcheck disable=SC2034
SKIPUNZIP=1

# XqFeng: 三星 HQM（硬件质量监控/埋点上报）在本机上会把 system_server 的
# "Hqm Thread2" 卡成内核态忙等，单核 100%，持续发热。原因是它要的两条通道都不存在：
#   * vendor HAL hqmserv（vendor.samsung.hardware.hqm@1.0）在 rc 里是 oneshot + disabled，
#     全机没有任何 start hqmserv 的触发；
#   * 内核没开 CONFIG_SEC_HQM_DEVICE，/sys/class/hqm/hqm_event 与 /dev/hqm* 都不存在。
# services.jar 本身容错（日志里有 "hqm.jar not found" 分支），所以直接摘掉 hqm.jar，
# 让 HqmManagerService 根本不被注册，线程也就不会创建。HQM 只做三星售后诊断/埋点，
# 去掉不影响任何用户功能。
LOG "- Removing Samsung HQM telemetry (hqm.jar) from system/framework"

for _F in system/system/framework/hqm.jar system/system/framework/hqm.jar.fsv_meta; do
    if [ -e "$WORK_DIR/$_F" ]; then
        rm -f "$WORK_DIR/$_F" || return 1
        LOG "- HQM: removed $_F"
    else
        LOG "- HQM: $_F not present, nothing to remove"
    fi
done
unset _F
