<p align="center">
  <img loading="lazy" src="readme-res/spidey-rom-boot.webp" width="260" alt="Spidey-ROM boot animation: a red spider, the name Spidey ROM and Powered by JeisonCadenaC"/>
</p>
<h1 align="center">Spidey-ROM</h1>
<p align="center">One UI 9 (Android 17) for the Galaxy S21 FE 5G Exynos, built with the UN1CA build system.</p>
<p align="center"><b>English</b> • <a href="README.es.md">Español</a></p>

> [!WARNING]
> **Experimental.** It has been tested on a single phone for a short time. Expect bugs, and do not use it as your daily driver yet.

# What is Spidey-ROM?
Spidey-ROM brings the One UI 9 firmware of the Galaxy S24 FE to the Exynos Galaxy S21 FE. This repository holds the build scripts, patches and device files. The build downloads the official Samsung firmware, applies the patches and produces a flashable zip.

It is a derivative of [UN1CA](https://github.com/salvogiangri/UN1CA) by salvogiangri, based on its [Android 17 port](https://github.com/Eend15/Unofficial-Un1ca-9810) by Eend15. It is **unofficial**: not affiliated with or supported by Samsung, Google, Marvel, UN1CA or any of the projects credited below. Please do not report Spidey-ROM bugs to them.

# Supported device
| Device | Codename | Model |
|---|---|---|
| Galaxy S21 FE 5G (Exynos 2100) | `r9s` | SM-G990E |

**The Snapdragon models (SM-G990B, SM-G990B2, SM-G990U and others) are not supported.** The installer refuses any other model.

# Status
| Feature | Status |
|---|---|
| Boot, touch, 120 Hz display option | ✅ Working |
| Wi-Fi (5 GHz) | ✅ Working |
| Bluetooth and NFC | ✅ Turn on without crashes; pairing and payments untested |
| SELinux enforcing, encrypted data | ✅ Kept |
| Cameras | 🧪 All 4 detected, photos and video untested |
| Fingerprint | 🧪 Sensor detected, enrolment untested |
| SIM, calls and mobile data | 🧪 Modem and both slots detected, not tested with a SIM |
| Custom boot animation | ✅ Working |
| Now Brief | ✅ Included |
| Galaxy AI: photo editor with object, shadow and reflection eraser, Interpreter, Call assistant, Bixby | 🧪 Included, not every function tested |

**Known issue:** the system hung and restarted itself once during testing. The cause is not known yet.

# Base
- **System:** Galaxy S24 FE, `SM-S721B/EUX`, S721BXXSHEZL2 (One UI 9)
- **Vendor:** Galaxy S21 FE, `SM-G990E/THL`, G990EXXSPHZL1
- **Adaptive colour tone:** Galaxy S24+, `SM-S926B/EUX`
- **Kernel:** [ChicletKernel](https://github.com/UN1CA/kernel_samsung_exynos2100) (Linux 5.4)
- **Features:** the [UN1CA](https://github.com/salvogiangri/UN1CA) mods and settings, including its Galaxy S25 features (Now Brief, Galaxy AI, adaptive colour tone, sounds)

# Installing
> [!CAUTION]
> Flashing can erase your data or leave your phone unusable, and unlocking the bootloader permanently trips Knox. You do this at your own risk.

You need an unlocked bootloader, a custom recovery (tested with OrangeFox), at least 50% battery and the **G990EXXSIGYI3** bootloader. The installer checks the model and the bootloader and stops if they do not match.

1. Back up your files, and your EFS partition from the recovery.
2. Boot into the recovery and flash the zip.
3. Coming from any other ROM or from stock: **Format Data**. This erases everything on the phone.
4. Reboot. The first boot takes a few minutes.

**Do not flash the full G990EXXSPHZL1 firmware with Odin** just to use this ROM: it raises the bootloader revision and cannot be undone.

# Building
You need Docker and about 200 GB of free space. On Windows, `dev/unica.ps1` builds inside a container. On Ubuntu 24.04:

```bash
git clone --recurse-submodules https://github.com/JeisonCadenaC/Spidey-ROM.git
cd Spidey-ROM
source buildenv.sh r9s
unica make_rom -z
```

Create your own signing keys as `security/rom_platform.{pk8,x509.pem}` and `security/rom_ota.{pk8,x509.pem}`. They are private and are never part of this repository, so a build signed with other keys cannot be installed over another one without formatting data.

The technical notes (what broke on Android 17 and how it was fixed) are in [dev/NOTAS.md](dev/NOTAS.md), in Spanish.

# Credits
This ROM exists thanks to other people's work:

- **[salvogiangri](https://github.com/salvogiangri)** and the [UN1CA contributors](https://github.com/salvogiangri/UN1CA/graphs/contributors): the build system, the original `r9s` support, KnoxPatch and most of the features
- **[Eend15](https://github.com/Eend15/Unofficial-Un1ca-9810)**: the Android 17 port of UN1CA this project starts from
- **xfwdrev**: ChicletKernel module and Exynos 2100 patches, and everyone behind [the kernel](https://github.com/UN1CA/kernel_samsung_exynos2100)
- **[MonsterROM](https://github.com/devcore94/MonsterROM)**: the SELinux type splits for Android 17
- **AuroraROM**: reference for the network and 32-bit fixes on this generation of phones
- **[malick186](https://github.com/malick186/S21-Ultra-5g-SM-G998B-Android-17-OneUI-9.5)**: reference for VaultKeeper on the S21 Ultra
- **ExtremeXT, MDNSSKNGHT, Majaahh, Fede2782, DavidArsene, someone5678, HELLBOY017, KhunHtetzNaing, utkustnr, yagzie, ata-kaner, duhansysl, nhglong, ShaDisNX255**: authors of the modules used here (see each `module.prop`)
- **[3arthur6](https://github.com/3arthur6/BluetoothLibraryPatcher)**: BluetoothLibraryPatcher
- **Android Open Source Project**: the boot animation player
- **Permanent Marker** by Font Diner (Apache 2.0): the font of the boot animation title

If your work is here and the credit is missing or wrong, open an issue and it will be fixed.

# License
The scripts and patches are under the [GNU GPL v3.0](LICENSE), like UN1CA. The kernel is under GPL-2.0 and its source is linked above. Samsung and Google apps, libraries, firmware and fonts belong to their owners and are **not** covered by this license. External tools keep their own licenses: [android-tools](https://github.com/nmeum/android-tools), [apktool](https://github.com/iBotPeaches/Apktool), [erofs-utils](https://github.com/sekaiacg/erofs-utils), [img2sdat](https://github.com/xpirt/img2sdat) and [platform_build](https://android.googlesource.com/platform/build/).

Samsung, Galaxy and One UI are trademarks of Samsung Electronics. Android is a trademark of Google LLC. This project is free and is not sold.
