# shellcheck shell=bash
SKIPUNZIP=1

# NFC is dead on this port because two NFC applications fight over the same
# shared user id. Device log from the 2026-12-25 2322 build:
#
#   W PackageManager: Failed to scan
#       /apex/com.android.nfcservices/priv-app/NfcNciApex@CP2A.260605.016:
#       Reconcile failed: Signature mismatch for shared user:
#       SharedUserSetting{android.uid.nfc/1027}
#   E AndroidRuntime: Caused by: java.lang.UnsupportedOperationException
#       at android.nfc.NfcAdapter.getNfcAdapter(NfcAdapter.java:860)
#       at com.samsung.android.nfc.SecNfcInjector$BasicModuleInjector.<init>
#
# /system/priv-app/SecNfc (com.samsung.android.nfc) already owns
# android.uid.nfc/1027, so the mainline module's NfcNciApex is rejected at scan
# time. With no NFC service application installed, every process that asks for
# an adapter - the Samsung NFC app included - gets
# UnsupportedOperationException, which is the "device crashes" dialog seen on
# first boot (260 crashes of com.android.nfc in one boot).
#
# Both files are byte identical to the SM-S9280 CHC firmware (SecNfc.apk
# 3494027 B, com.android.nfcservices.capex 3924525 B), so this is not a file
# swap problem: it is the A13 China base's Samsung NFC app being kept next to
# the A17 source system's NFC mainline module.
#
# Drop the Samsung app (and its resource overlay, whose target disappears with
# it) and let the module claim the uid, so NFC is served by the module's
# NfcNci. If the Settings "NFC and payment" page turns out to need Samsung's
# own implementation, the fallback is to keep SecNfc and patch its injector to
# tolerate a missing adapter instead - but that leaves NFC non functional.
#
# Revert by deleting this module.
LOG "- Removing SecNfc so the nfcservices module can own android.uid.nfc"
DELETE_FROM_WORK_DIR "system" "system/priv-app/SecNfc" || return 1
LOG "- Removing the China NFC resource overlay of the removed app"
DELETE_FROM_WORK_DIR "system" "system/app/NfcRROverlayChina" || return 1
