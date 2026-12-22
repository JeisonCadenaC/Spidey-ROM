# ueventd only imports /vendor/etc/ueventd.rc, the legacy /vendor/ueventd.rc path is gone
if [ -f "$WORK_DIR/vendor/ueventd.rc" ]; then
    LOG "- Moving /vendor/ueventd.rc to /vendor/etc/ueventd.rc"
    EVAL "cp -a \"$WORK_DIR/vendor/ueventd.rc\" \"$WORK_DIR/vendor/etc/ueventd.rc\""
    SET_METADATA "vendor" "etc/ueventd.rc" 0 0 644 "u:object_r:vendor_configs_file:s0"
    DELETE_FROM_WORK_DIR "vendor" "ueventd.rc"
fi

# A failed vendor self test reboots the device, and the system already runs its own
DELETE_FROM_WORK_DIR "vendor" "etc/init/boringssl_self_test.rc"

# Newer Bionic calls mremap with MREMAP_MAYMOVE alone, which kills the Codec2 HAL.
# codec2.vendor.ext.policy in the same vendor already allows it.
LOG "- Allowing MREMAP_MAYMOVE in the Codec2 seccomp policy"
EVAL "sed -i \"s/^mremap: arg3 == 3$/mremap: arg3 == 3 || arg3 == MREMAP_MAYMOVE/\" \"$WORK_DIR/vendor/etc/seccomp_policy/samsung.software.media.c2-base-policy\""
