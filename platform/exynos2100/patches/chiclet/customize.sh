# Pinned, so every build ships the same kernel and does not depend on the rate-limited GitHub API
KERNEL_TAG="v7"
KERNEL_ARCHIVE="ChicletKernel-UPSTREAM-v7_r9s_VANILLA_OFFICIAL_20-08-2026_09-51-26.zip"
KERNEL_SHA256="c7ccb3546af5461f176253076a3e8b795d973bda9be39d6a16231b990d22ac79"

LOG_STEP_IN "- Downloading vanilla kernel variant"
if [[ -d "$TMP_DIR" ]]; then
    EVAL "rm -rf \"$TMP_DIR\""
fi
mkdir -p "$TMP_DIR"

DOWNLOAD_FILE "https://github.com/UN1CA/kernel_samsung_exynos2100/releases/download/$KERNEL_TAG/$KERNEL_ARCHIVE" \
    "$TMP_DIR/$KERNEL_ARCHIVE" || ABORT "Failed to download $KERNEL_ARCHIVE"
EVAL "echo \"$KERNEL_SHA256  $TMP_DIR/$KERNEL_ARCHIVE\" | sha256sum -c"

for i in "boot" "dtbo" "vendor_boot"; do
    LOG "- Replacing $i.img"

    EVAL "unzip -o \"$TMP_DIR/$KERNEL_ARCHIVE\" \"files/$i.img\" -d \"$TMP_DIR\""

    if [[ -f "$WORK_DIR/kernel/$i.img" ]]; then
        EVAL "rm -f \"$WORK_DIR/kernel/$i.img\""
    fi

    EVAL "mv \"$TMP_DIR/files/$i.img\" \"$WORK_DIR/kernel/$i.img\""
done

EVAL "rm -rf \"$TMP_DIR\""

LOG_STEP_OUT

unset KERNEL_TAG KERNEL_ARCHIVE KERNEL_SHA256
