SOURCE_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$SOURCE_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$SOURCE_FIRMWARE")"

if [[ "$(sha1sum "$WORK_DIR/system/system/apex/com.android.bt.apex" | cut -d " " -f 1)" != \
        "$(sha1sum "$FW_DIR/$SOURCE_FIRMWARE_PATH/system/system/apex/com.android.bt.apex" | cut -d " " -f 1)" ]]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    unset SOURCE_FIRMWARE_PATH
    return 0
fi

# [
LOG_MISSING_PATCHES()
{
    local MESSAGE="Missing SPF patches for condition ($1: [${!1}], $2: [${!2}])"

    if $DEBUG; then
        LOGW "$MESSAGE"
    else
        ABORT "${MESSAGE}. Aborting"
    fi
}
# ]

if [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
fi

DECODE_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"
EXTRACT_PAYLOAD
# The Bluetooth app folder carries the platform build ID (e.g. Bluetooth@CP2A.260605.016).
BT_APP_DIR="$(basename "$(find "$TMP_DIR/unknown/apex_payload/app" -mindepth 1 -maxdepth 1 -type d -name "Bluetooth@*" | head -n 1)")"
[ -n "$BT_APP_DIR" ] || ABORT "Bluetooth app not found in com.android.bt.apex"

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE
if $SOURCE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
    if ! $TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Disable SUPPORT_A2DPSINK_PROFILE support\" to apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BT_APP_DIR/Bluetooth.apk" \
            "$MODPATH/a2dp_sink/Bluetooth.apk/0001-Disable-SUPPORT_A2DPSINK_PROFILE-support.patch" \
            > /dev/null
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/javalib/framework-bluetooth.jar"
        LOG "- Applying \"Disable SUPPORT_A2DPSINK_PROFILE support\" to apex_payload/javalib/framework-bluetooth.jar"
        APPLY_PATCH "system" "system/framework/framework-bluetooth.jar" \
            "$MODPATH/a2dp_sink/framework-bluetooth.jar/0001-Disable-SUPPORT_A2DPSINK_PROFILE-support.patch" \
            > /dev/null
    fi
else
    if $TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE" "TARGET_BLUETOOTH_SUPPORT_A2DPSINK_PROFILE"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_A2DP_SBM
if ! $SOURCE_BLUETOOTH_SUPPORT_A2DP_SBM; then
    if $TARGET_BLUETOOTH_SUPPORT_A2DP_SBM; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_A2DP_SBM support\" to apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        SMALI_PATCH "system" "system/app/$BT_APP_DIR/Bluetooth.apk" \
            "smali/com/android/bluetooth/a2dp/A2dpSbmManager.smali" "replace" \
            '<init>(ZLandroid/media/AudioManager;Lcom/android/bluetooth/btservice/AdapterService;)V' \
            'iput-boolean p1, p0, Lcom/android/bluetooth/a2dp/A2dpSbmManager;->SUPPORT_A2DP_SBM:Z' \
            '    const/4 p1, 0x1\n\n    iput-boolean p1, p0, Lcom/android/bluetooth/a2dp/A2dpSbmManager;->SUPPORT_A2DP_SBM:Z' \
            > /dev/null
    fi
else
    if ! $TARGET_BLUETOOTH_SUPPORT_A2DP_SBM; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_A2DP_SBM" "TARGET_BLUETOOTH_SUPPORT_A2DP_SBM"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF
if ! $SOURCE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
    if $TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_HEAD_SAR_BACKOFF support\" to apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BT_APP_DIR/Bluetooth.apk" \
            "$MODPATH/head_sar/Bluetooth.apk/0001-Enable-SUPPORT_HEAD_SAR_BACKOFF-support.patch" \
            > /dev/null
    fi
else
    if ! $TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF; then
        # TODO handle this condition
        LOG_MISSING_PATCHES "SOURCE_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF" "TARGET_BLUETOOTH_SUPPORT_HEAD_SAR_BACKOFF"
    fi
fi

# SEC_PRODUCT_FEATURE_BLUETOOTH_SUPPORT_XLNA_CONTROL
if $SOURCE_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
    if ! $TARGET_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Disable SUPPORT_XLNA_CONTROL support\" to apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BT_APP_DIR/Bluetooth.apk" \
            "$MODPATH/xlna/Bluetooth.apk/0001-Disable-SUPPORT_XLNA_CONTROL-support.patch" \
            > /dev/null
    fi
else
    if $TARGET_BLUETOOTH_SUPPORT_XLNA_CONTROL; then
        DECODE_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        LOG "- Applying \"Enable SUPPORT_XLNA_CONTROL support\" to apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
        APPLY_PATCH "system" "system/app/$BT_APP_DIR/Bluetooth.apk" \
            "$MODPATH/xlna/Bluetooth.apk/0001-Enable-SUPPORT_XLNA_CONTROL-support.patch" \
            > /dev/null
    fi
fi

# Disable VaultKeeper support
# Before: [ldrb w8, [x20, #0x4b5]; tbnz w8, #0, #+0xa8] (Android 17; Android 16 was 28f7773948050037)
# After: [b #0xXXXXXX]
LOG "- Patching \"88d6523948050037\" to \"88d652392a000014\" in apex_payload/lib64/libbluetooth_jni.so"
HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
    "88d6523948050037" "88d652392a000014" > /dev/null

# Legacy Broadcom controllers (Exynos9810: BCM4361) answer the Samsung vendor capabilities command with 16 bytes in an
# older layout. The Android 17 stack maps them onto its 25-byte struct and turns on DBFW/DBFW+ features, then sends
# DBFW+ vendor commands (0xFDF1) the chip never answers -> HCI timeout -> stack abort (error 225), Bluetooth switches
# itself off again right after enabling.
if [[ "$TARGET_PLATFORM" == "exynos9810" ]]; then
    # btif_dm_vsc_getvendorcapabilities_cback: copy only status + fields 1-6 (up to rpa_offloading); DBFW, DBFW+,
    # NOC RSSI, page offloading, ... stay 0, so every DBFW+ path reports "DBFW+ is not supported".
    # Before: [cmp w27, #0x19; stp x24, x25, [sp, #0x38]; csel w22, w27, w22, lo]
    # After: [cmp w27, #0x19; stp x24, x25, [sp, #0x38]; mov w22, #0x7]
    LOG "- Patching \"7f670071f8e703a97633961a\" to \"7f670071f8e703a9f6008052\" in apex_payload/lib64/libbluetooth_jni.so"
    HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
        "7f670071f8e703a97633961a" "7f670071f8e703a9f6008052" > /dev/null
    # End of the same callback: unconditional "LE connection fail debug" DBFW+ command (0xFDF1, 0x06, 0x01a0).
    # Before: [mov w0, #0xfdf1; mov w1, #0x6; mov x3, xzr; strh wzr, [sp, #0x94]; str w8, [sp, #0x90]; blr x9]
    # After: [... ; nop]
    LOG "- Patching \"20be9f52c1008052e3031faaff2b0179e89300b920013fd6\" to \"20be9f52c1008052e3031faaff2b0179e89300b91f2003d5\" in apex_payload/lib64/libbluetooth_jni.so"
    HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
        "20be9f52c1008052e3031faaff2b0179e89300b920013fd6" "20be9f52c1008052e3031faaff2b0179e89300b91f2003d5" > /dev/null
    # Guard legacy btif_a2dp_audio_interface_start_session fallback against aborting (Check failed: btAudio != nullptr)
    # if vendor.audio-hal restarts while A2DP is active.
    LOG "- Patching \"3f2303d55e8600f8fd7bbba9fc0b00f9\" to \"3f2303d5bf2303d5c0035fd61f2003d5\" in apex_payload/lib64/libbluetooth_jni.so"
    HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
        "3f2303d55e8600f8fd7bbba9fc0b00f9" "3f2303d5bf2303d5c0035fd61f2003d5" > /dev/null
    LOG "- Patching \"08655a391f05007181000054adcd0594\" to \"08655a391f05007104000014adcd0594\" in apex_payload/lib64/libbluetooth_jni.so"
    HEX_PATCH "$TMP_DIR/unknown/apex_payload/lib64/libbluetooth_jni.so" \
        "08655a391f05007181000054adcd0594" "08655a391f05007104000014adcd0594" > /dev/null
fi

# The APEX links to the few /system libs it loads. The HIDL libvkmanager.so (see platform/exynos2100/patches/blobs) needs
# two more than the donor's AIDL one, without them Bluetooth can not load libbluetooth_jni.so and crashes.
if readelf -d "$WORK_DIR/system/system/lib64/libvkmanager.so" | grep -q "vaultkeeper@2.0.so"; then
    for f in "libhidlbase.so" "vendor.samsung.hardware.security.vaultkeeper@2.0.so"; do
        LOG "- Adding $f link to apex_payload/lib64"
        ln -s "/system/lib64/$f" "$TMP_DIR/unknown/apex_payload/lib64/$f"
        sed -n "s|^\(.*\)lib64/libvkmanager\.so |\1lib64/$f |p" "$TMP_DIR/unknown/fs_config-apex_payload" \
            >> "$TMP_DIR/unknown/fs_config-apex_payload.new"
        sed -n "s|^\(.*\)lib64/libvkmanager\\\\\.so |\1lib64/${f//./\\\\.} |p" "$TMP_DIR/unknown/file_context-apex_payload" \
            >> "$TMP_DIR/unknown/file_context-apex_payload.new"
    done
    for f in "fs_config" "file_context"; do
        [ "$(wc -l < "$TMP_DIR/unknown/$f-apex_payload.new")" -eq "2" ] || ABORT "libvkmanager.so not found in $f of com.android.bt.apex"
        cat "$TMP_DIR/unknown/$f-apex_payload.new" >> "$TMP_DIR/unknown/$f-apex_payload"
        rm -f "$TMP_DIR/unknown/$f-apex_payload.new"
    done
fi

BUILD_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/app/$BT_APP_DIR/Bluetooth.apk"
BUILD_APK_IN_APEX "$TMP_DIR/unknown/apex_payload/javalib/framework-bluetooth.jar"
BUILD_PAYLOAD
SIGN_PAYLOAD "com.android.bt"
BUILD_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"
SIGN_APEX "$WORK_DIR/system/system/apex/com.android.bt.apex"

rm -rf "$TMP_DIR"

unset SOURCE_FIRMWARE_PATH
unset BT_APP_DIR
unset -f LOG_MISSING_PATCHES
