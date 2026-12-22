if [ ! -f "$SRC_DIR/security/$ROM_PLATFORM_CERT.x509.pem" ]; then
    ABORT "File not found: security/$ROM_PLATFORM_CERT.x509.pem"
fi

APPLY_PATCH "system" "system/framework/services.jar" "$MODPATH/services.jar/0001-Allow-custom-platform-signature.patch"

CERT_SIGNATURE="$(sed "/CERTIFICATE/d" "$SRC_DIR/security/$ROM_PLATFORM_CERT.x509.pem" | tr -d "\r\n" | base64 -d | xxd -p -c 0)"
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali_classes2/com/android/server/pm/InstallPackageHelper.smali" "replace" \
    '<init>(Lcom/android/server/pm/PackageManagerService;Lcom/android/server/pm/AppDataHelper;Lcom/android/server/pm/RemovePackageHelper;Lcom/android/server/pm/DeletePackageHelper;Lcom/android/server/pm/BroadcastHelper;)V' \
    'CONFIG_CUSTOM_PLATFORM_SIGNATURE' \
    "$CERT_SIGNATURE" \
    > /dev/null

unset CERT_SIGNATURE
