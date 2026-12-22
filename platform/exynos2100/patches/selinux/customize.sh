# The vendor policy of these devices is version 30.0. Android 17 dropped that mapping, and without it
# init cannot build the policy and reboots, so take Samsung's from the target firmware.
for f in 30.0.cil 30.0.compat.cil; do
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system" "system/etc/selinux/mapping/$f" 0 0 644 "u:object_r:sepolicy_file:s0"
    ADD_TO_WORK_DIR "$TARGET_FIRMWARE" "system_ext" "etc/selinux/mapping/$f" 0 0 644 "u:object_r:system_file:s0"
done
unset f

# Types that Android 17 split out of others (from MonsterROM's r9s port)
LOG "- Adding the Android 17 type splits to /system/system/etc/selinux/mapping/30.0.cil"
EVAL "LC_ALL=C git apply --unsafe-paths --directory=\"$WORK_DIR/system/system/etc/selinux\" \"$MODPATH/0001-Backport-public-type-splits-to-API30.patch\""

# Android 17 labels this path as sysfs_usb; two different labels for one path is a policy error
LOG "- Removing the duplicated /sys/bus/usb/devices label from the vendor policy"
sed -i '/^(genfscon sysfs "\?\/bus\/usb\/devices"\? /d' "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"

# These devices allocate graphics memory from /dev/ion. Android 17 dropped its label, so the graphics
# allocator could not open it and SurfaceFlinger aborted ("output buffer not gpu writeable").
# The vendor policy still allows the rest; gpuservice and zygote only had the access in the platform one.
LOG "- Restoring the /dev/ion label and access in the vendor policy"
echo "/dev/ion    u:object_r:ion_device:s0" >> "$WORK_DIR/vendor/etc/selinux/vendor_file_contexts"
{
    echo "(allow gpuservice ion_device (chr_file (ioctl read getattr lock map open watch watch_reads)))"
    echo "(allow zygote ion_device (chr_file (ioctl read getattr lock map open watch watch_reads)))"
} >> "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"

# Android 17 moved ro.telephony.sim_slots.count to telephony_config_prop, which this vendor service could not set.
LOG "- Allowing secril_config_svc to set the SIM slot count"
echo "(allow vendor_secril_config_svc telephony_config_prop (property_service (set)))" \
    >> "$WORK_DIR/vendor/etc/selinux/vendor_sepolicy.cil"
