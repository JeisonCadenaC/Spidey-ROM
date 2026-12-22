# Android 17 wants kernel 5.10+ for its network BPF programs and init reboots if they do not load.
# The kernel 5.4 programs are still in the APEX, so let the loader pick them. Same approach as AuroraROM
# (r9q, kernel 5.4) and Daidoz's tethering_legacy (exynos990).
TETHERING_APEX="$WORK_DIR/system/system/apex/com.google.android.tethering_compressed.apex"
SERVICE_CONNECTIVITY="$TMP_DIR/unknown/apex_payload/javalib/service-connectivity.jar"

if [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
fi

DECODE_APEX "$TETHERING_APEX"
EXTRACT_PAYLOAD

# "Android 25Q4 requires kernel 5.10."
# Before: [cmp w10, #0x284; b.hi #0x24; adrp x10, #0x10e000; ldrb w10, [x10, #0x124]]
# After: [... ; b #0x24; ...]
HEX_PATCH "$TMP_DIR/unknown/apex_payload/bin/netbpfload" \
    "5f110a71280100546a0800d04a914439" "5f110a71090000146a0800d04a914439"

# The kernel 5.4 traffic stats programs are limited to API 36.0, so select the programs as API 36.0
# Before: [ldp w5, w6, [x25, #0x1c]; ldr w4, [x8, #0xf4]; cmp w4, w5]
# After: [... ; mov w4, #3600; ...]
HEX_PATCH "$TMP_DIR/unknown/apex_payload/bin/netbpfload" \
    "259b432904f540b99f00056b" "259b432904c281529f00056b"

# These two listeners read BPF ring buffers, which need kernel 5.10+, and crash system_server without them.
# They only report local network access to the privacy dashboard and metrics.
DECODE_APK_IN_APEX "$SERVICE_CONNECTIVITY"
SMALI_PATCH "system" "system/framework/service-connectivity.jar" \
    "smali/android/net/connectivity/com/android/server/ConnectivityService\$Dependencies.smali" "return" \
    'getLocalNetEventListener(Landroid/content/pm/PackageManager;Landroid/app/AppOpsManager;Landroid/os/Looper;ZZ)Landroid/net/connectivity/com/android/server/connectivity/LocalNetEventListener;' \
    'null'
SMALI_PATCH "system" "system/framework/service-connectivity.jar" \
    "smali/android/net/connectivity/com/android/server/ConnectivityService.smali" "replace" \
    'systemReadyInternal()V' \
    'invoke-static {}, Landroid/net/connectivity/com/android/server/connectivity/BpfEventPoller;->nativeInitLoopbackEventConsumer()V' \
    'nop'
BUILD_APK_IN_APEX "$SERVICE_CONNECTIVITY"

BUILD_PAYLOAD
SIGN_PAYLOAD "com.android.tethering"
BUILD_APEX "$TETHERING_APEX"
SIGN_APEX "$TETHERING_APEX"

rm -rf "$TMP_DIR"

unset TETHERING_APEX SERVICE_CONNECTIVITY
