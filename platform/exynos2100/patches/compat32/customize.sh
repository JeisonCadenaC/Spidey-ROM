# The One UI 9 donor is 64-bit only, but the Exynos 2100 vendor still runs 32-bit HALs
# (audio, OMX, DRM...). Bring back the native 32-bit side of the stock One UI 8 firmware:
# - linker and Bionic inside com.android.runtime, where linkerconfig expects them
# - the libraries those HALs need in /system/lib. The stock libbinder is Android 16 QPR and
#   already uses the same IServiceManager transaction codes as Android 17
# There is no 32-bit ART, apps stay 64-bit only.
if [ -f "$WORK_DIR/system/system/lib/libc.so" ]; then
    LOG "\033[0;33m! Nothing to do\033[0m"
    return 0
fi

# [
MOUNT_APEX()
{
    local APEX="$1"
    local NAME="$2"

    mkdir -p "$TMP_DIR/$NAME"
    EVAL "unzip -p \"$APEX\" apex_payload.img > \"$TMP_DIR/$NAME.img\""
    EVAL "sudo mount -o ro \"$TMP_DIR/$NAME.img\" \"$TMP_DIR/$NAME\""
}

# <mount point> <path>...
LIST_METADATA()
{
    local ROOT="$1"
    shift

    local f
    while IFS= read -r f; do
        # The root itself is " <uid> <gid> <mode>" in fs_config and "/ <label>" in file_context
        local ENTRY="${f#"$ROOT"}"
        echo "${ENTRY#/} $(sudo stat -c "%u %g %a" "$f") capabilities=0x0" >> "$TMP_DIR/fs_config"
        echo "$(_HANDLE_SPECIAL_CHARS "${ENTRY:-/}") $(sudo getfattr -n security.selinux --only-values -h --absolute-names "$f" | tr -d "\0")" \
            >> "$TMP_DIR/file_context"
    done < <(sudo find "$@" -not -name "lost+found")
}
# ]

COMPAT32_FW="$FW_DIR/$(cut -d "/" -f 1 -s <<< "$TARGET_FIRMWARE")_$(cut -d "/" -f 2 -s <<< "$TARGET_FIRMWARE")"
RUNTIME_APEX="$WORK_DIR/system/system/apex/com.android.runtime.apex"

[ -d "$TMP_DIR" ] && EVAL "rm -rf \"$TMP_DIR\""
mkdir -p "$TMP_DIR"
MOUNT_APEX "$RUNTIME_APEX" "runtime"
MOUNT_APEX "$COMPAT32_FW/system/system/apex/com.android.runtime.apex" "runtime32"
MOUNT_APEX "$COMPAT32_FW/system/system/apex/com.android.i18n.apex" "i18n32"

LOG_STEP_IN "- Adding stock 32-bit libraries"
python3 "$MODPATH/list_lib32.py" "$WORK_DIR/vendor" "$WORK_DIR/system/system" \
    "$COMPAT32_FW/system/system/lib" "$TMP_DIR/i18n32/lib" \
    > "$TMP_DIR/lib32.list" 2> "$TMP_DIR/lib32.missing" || ABORT "Failed to list the 32-bit libraries"
while IFS= read -r f; do
    if [[ "$f" == "$COMPAT32_FW/"* ]]; then
        ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib/$(basename "$f")"
    else
        # Bionic loads ICU from its APEX, but the donor one is 64-bit only
        EVAL "cp \"$f\" \"$WORK_DIR/system/system/lib/$(basename "$f")\""
        SET_METADATA "system" "system/lib/$(basename "$f")" 0 0 644 "u:object_r:system_lib_file:s0"
    fi
done < "$TMP_DIR/lib32.list"
# Bionic, plus libraries loaded with dlopen that DT_NEEDED does not show
for f in "libc.so" "libdl.so" "libdl_android.so" "libm.so" "libnetd_client.so" "libcgrouprc.so"; do
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/lib/$f"
done
ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/bin/linker"
while IFS= read -r f; do
    LOG "- Not in the stock system: $f"
done < "$TMP_DIR/lib32.missing"
LOG_STEP_OUT

LOG_STEP_IN "- Adding 32-bit linker and Bionic to com.android.runtime.apex"
APEX_DIR="$TMP_DIR/apex"
EVAL "apktool d -j \"$(nproc)\" -o \"$APEX_DIR\" -r \"$RUNTIME_APEX\""
EVAL "sudo cp -a -T \"$TMP_DIR/runtime\" \"$TMP_DIR/payload\""
EVAL "sudo rm -rf \"$TMP_DIR/payload/lost+found\""
EVAL "sudo cp -a \"$TMP_DIR/runtime32/lib\" \"$TMP_DIR/payload/lib\""
EVAL "sudo cp -a \"$TMP_DIR/runtime32/bin/linker\" \"$TMP_DIR/runtime32/bin/crash_dump32\" \"$TMP_DIR/payload/bin\""
EVAL "sudo chown -hR \"$(whoami):$(whoami)\" \"$TMP_DIR/payload\""
LIST_METADATA "$TMP_DIR/runtime" "$TMP_DIR/runtime"
LIST_METADATA "$TMP_DIR/runtime32" "$TMP_DIR/runtime32/lib" \
    "$TMP_DIR/runtime32/bin/linker" "$TMP_DIR/runtime32/bin/crash_dump32"
sort -o "$TMP_DIR/fs_config" "$TMP_DIR/fs_config"
sort -o "$TMP_DIR/file_context" "$TMP_DIR/file_context"
EVAL "sudo umount \"$TMP_DIR/runtime\" \"$TMP_DIR/runtime32\" \"$TMP_DIR/i18n32\""

EVAL "rm -f \"$APEX_DIR/unknown/apex_payload.img\""
EVAL "\"$SRC_DIR/scripts/build_fs_image.sh\" \"ext4\" --no-avb -o \"$APEX_DIR/unknown/apex_payload.img\" -p \"system\" \
    \"$TMP_DIR/payload\" \"$TMP_DIR/file_context\" \"$TMP_DIR/fs_config\""
# Same signing steps as unica/patches/bluetooth
EVAL "avbtool add_hashtree_footer --do_not_generate_fec --algorithm \"SHA256_RSA4096\" --hash_algorithm \"sha256\" \
    --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\" --prop \"apex.key:com.android.runtime\" \
    --salt \"$(sha256sum "$APEX_DIR/unknown/apex_manifest.pb" | cut -d " " -f 1)\" --image \"$APEX_DIR/unknown/apex_payload.img\""
EVAL "avbtool extract_public_key --key \"$SRC_DIR/security/avb/testkey_rsa4096.pem\" --output \"$APEX_DIR/unknown/apex_pubkey\""
mkdir -p "$APEX_DIR/build/apk"
EVAL "cp -a \"$APEX_DIR/original/META-INF\" \"$APEX_DIR/build/apk/META-INF\""
EVAL "apktool b -j \"$(nproc)\" \"$APEX_DIR\""
EVAL "signapk -a 4096 --align-file-size \"$SRC_DIR/security/$ROM_PLATFORM_CERT.x509.pem\" \"$SRC_DIR/security/$ROM_PLATFORM_CERT.pk8\" \
    \"$APEX_DIR/dist/com.android.runtime.apex\" \"$RUNTIME_APEX\""
LOG_STEP_OUT

# Without a 32-bit ART there is no secondary zygote nor 32-bit apps
SET_PROP "vendor" "ro.zygote" "zygote64"
SET_PROP "vendor" "ro.vendor.product.cpu.abilist" "arm64-v8a"
SET_PROP "vendor" "ro.vendor.product.cpu.abilist32" ""
# init reads the odm list before the vendor one
SET_PROP "odm" "ro.odm.product.cpu.abilist" "arm64-v8a"
SET_PROP "odm" "ro.odm.product.cpu.abilist32" ""

EVAL "rm -rf \"$TMP_DIR\""
unset COMPAT32_FW RUNTIME_APEX APEX_DIR
unset -f MOUNT_APEX LIST_METADATA
