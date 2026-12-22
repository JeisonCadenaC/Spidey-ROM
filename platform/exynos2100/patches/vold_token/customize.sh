# On devices launched with Android 11 or older, LockSettingsService also hands the Gatekeeper token to vold to
# open the user data. The donor vold is built without token support and rejects it, so the data stays locked
# after entering the right PIN. Take the path without token, like on the donor.
# - if (mFirstApiLevel <= 30) -> if (mFirstApiLevel <= 0)
SMALI_PATCH "system" "system/framework/services.jar" \
    "smali_classes2/com/android/server/locksettings/LockSettingsService.smali" "replace" \
    'unlockCeStorage(ILcom/android/server/locksettings/SyntheticPasswordManager$SyntheticPassword;)V' \
    'const/16 v4, 0x1e' \
    'const/16 v4, 0x0'
