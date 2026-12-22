TARGET_FIRMWARE_PATH="$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"

TARGET_SCREEN_RESOLUTION="$(printf "%d" "0x$(READ_BYTES_AT "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/media/bootsamsung.qmg" "6" "2")")"
TARGET_SCREEN_RESOLUTION+="x"
TARGET_SCREEN_RESOLUTION+="$(printf "%d" "0x$(READ_BYTES_AT "$FW_DIR/$TARGET_FIRMWARE_PATH/system/system/media/bootsamsung.qmg" "8" "2")")"

if [ -d "$MODPATH/$TARGET_SCREEN_RESOLUTION" ]; then
    LOG "- Adding 2024 boot animation blobs ($TARGET_SCREEN_RESOLUTION)"
    EVAL "cp -a \"$MODPATH/$TARGET_SCREEN_RESOLUTION/\"* \"$WORK_DIR/system/system/media\""

    # Samsung's player only reads QMG, which only Samsung can encode. The Android 17 one (bootanimation and its
    # *_preapex libraries, from Google's CP2A.260605.012 GSI) plays bootanimation.zip. See dev/bootanim/render.py.
    if [ -f "$MODPATH/$TARGET_SCREEN_RESOLUTION/bootanimation.zip" ]; then
        LOG "- Using the AOSP boot animation player"
        EVAL "cp \"$MODPATH/aosp/bootanimation\" \"$WORK_DIR/system/system/bin/bootanimation\""
        EVAL "cp \"$MODPATH/aosp/\"*.so \"$WORK_DIR/system/system/lib64\""
        for f in "$MODPATH/aosp/"*.so; do
            SET_METADATA "system" "system/lib64/$(basename "$f")" 0 0 644 "u:object_r:system_lib_file:s0"
        done
        for f in "bootanimation.zip" "shutdownanimation.zip"; do
            SET_METADATA "system" "system/media/$f" 0 0 644 "u:object_r:system_file:s0"
        done
        unset f
    fi
else
    LOGW "No boot animation blobs available for $TARGET_SCREEN_RESOLUTION resolution. Skipping"
fi

unset TARGET_FIRMWARE_PATH TARGET_SCREEN_RESOLUTION
