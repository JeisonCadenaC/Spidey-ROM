# Android 17 refuses to change static final fields through reflection in apps that target SDK 37, so the
# Google Photos, Play Integrity, games and camera hooks fail with IllegalAccessException.
# Drop "final" from the fields those hooks write.
if [ "$SOURCE_PLATFORM_SDK_VERSION" -ge "37" ]; then
    for FIELD in "BRAND" "DEVICE" "FINGERPRINT" "ID" "MANUFACTURER" "MODEL" "PRODUCT" "TYPE"; do
        SMALI_PATCH "system" "system/framework/framework.jar" \
            "smali_classes3/android/os/Build.smali" "replaceall" \
            "static final \([a-z-]* \)\{0,1\}$FIELD:" \
            "static \1$FIELD:"
    done
    for FIELD in "DEVICE_INITIAL_SDK_INT" "INCREMENTAL" "RELEASE" "SECURITY_PATCH" "SEM_FIRST_SDK_INT"; do
        SMALI_PATCH "system" "system/framework/framework.jar" \
            'smali_classes3/android/os/Build$VERSION.smali' "replaceall" \
            "static final \([a-z-]* \)\{0,1\}$FIELD:" \
            "static \1$FIELD:"
    done
    unset FIELD
fi
