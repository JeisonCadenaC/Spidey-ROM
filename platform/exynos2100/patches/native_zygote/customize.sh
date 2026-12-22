# The Android 17 native zygote drops every capability it knows from its children, including PERFMON, BPF and
# CHECKPOINT_RESTORE, which kernel 5.4 does not have. The kernel answers EINVAL and the child panics, then
# system_server waits for it for a minute while holding the process start thread and the watchdog kills it.
# Report those capabilities as not being in the bounding set, like the Java zygote does.
# - cap::cap_within_bound()
# Before: [cmn w0, #1; b.eq #0x24; cmp w0, #0]
# After: [cmn w0, #1; nop; cmp w0, #0]
HEX_PATCH "$WORK_DIR/system/system/lib64/libcap_rust.dylib.so" \
    "1f040031200100541f000071" "1f0400311f2003d51f000071"
