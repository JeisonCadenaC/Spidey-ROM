<p align="center">
  <img loading="lazy" src="readme-res/spidey-rom-boot.webp" width="260" alt="Animación de arranque de Spidey-ROM: una araña roja, el nombre Spidey ROM y Powered by JeisonCadenaC"/>
</p>
<h1 align="center">Spidey-ROM</h1>
<p align="center">One UI 9 (Android 17) para el Galaxy S21 FE 5G Exynos, hecha con el sistema de compilación de UN1CA.</p>
<p align="center"><a href="README.md">English</a> • <b>Español</b></p>

> [!WARNING]
> **Experimental.** Se ha probado en un solo teléfono y durante poco tiempo. Tendrá fallos; todavía no la uses en tu teléfono de todos los días.

# ¿Qué es Spidey-ROM?
Spidey-ROM lleva el firmware One UI 9 del Galaxy S24 FE al Galaxy S21 FE Exynos. Este repositorio contiene los scripts, los parches y los archivos del dispositivo. La compilación descarga el firmware oficial de Samsung, aplica los parches y genera un ZIP instalable.

Es un derivado de [UN1CA](https://github.com/salvogiangri/UN1CA), de salvogiangri, y parte de su [port a Android 17](https://github.com/Eend15/Unofficial-Un1ca-9810), de Eend15. **No es oficial**: no tiene relación ni soporte de Samsung, Google, Marvel, UN1CA ni de los proyectos citados abajo. Por favor, no les reportes a ellos los fallos de Spidey-ROM.

# Dispositivo compatible
| Dispositivo | Nombre en clave | Modelo |
|---|---|---|
| Galaxy S21 FE 5G (Exynos 2100) | `r9s` | SM-G990E |

**Los modelos Snapdragon (SM-G990B, SM-G990B2, SM-G990U y otros) no son compatibles.** El instalador rechaza cualquier otro modelo.

# Estado
| Función | Estado |
|---|---|
| Arranque, táctil, opción de 120 Hz | ✅ Funciona |
| Wi-Fi (5 GHz) | ✅ Funciona |
| Bluetooth y NFC | ✅ Encienden sin cierres; sin probar emparejamiento ni pagos |
| SELinux enforcing y datos cifrados | ✅ Se mantienen |
| Cámaras | 🧪 Detecta las 4; fotos y video sin probar |
| Huella | 🧪 Sensor detectado; registro sin probar |
| SIM, llamadas y datos móviles | 🧪 Detecta el módem y las dos ranuras; sin probar con una SIM |
| Animación de arranque propia | ✅ Funciona |
| Now Brief | ✅ Incluido |
| Galaxy AI: editor de fotos con borrador de objetos, sombras y reflejos, Intérprete, asistente de llamadas, Bixby | 🧪 Incluido; no se han probado todas las funciones |

**Fallo conocido:** el sistema se quedó colgado y se reinició solo una vez durante las pruebas. Todavía no se sabe la causa.

# Base
- **Sistema:** Galaxy S24 FE, `SM-S721B/EUX`, S721BXXSHEZL2 (One UI 9)
- **Vendor:** Galaxy S21 FE, `SM-G990E/THL`, G990EXXSPHZL1
- **Tono de color adaptable:** Galaxy S24+, `SM-S926B/EUX`
- **Kernel:** [ChicletKernel](https://github.com/UN1CA/kernel_samsung_exynos2100) (Linux 5.4)
- **Funciones:** los módulos y ajustes de [UN1CA](https://github.com/salvogiangri/UN1CA), incluidas sus funciones del Galaxy S25 (Now Brief, Galaxy AI, tono de color adaptable, sonidos)

# Instalación
> [!CAUTION]
> Instalar una ROM puede borrar tus datos o dejar el teléfono inservible, y desbloquear el bootloader desactiva Knox para siempre. Lo haces bajo tu propio riesgo.

Necesitas el bootloader desbloqueado, un recovery personalizado (probado con OrangeFox), al menos 50 % de batería y el bootloader **G990EXXSIGYI3**. El instalador comprueba el modelo y el bootloader, y se detiene si no coinciden.

1. Haz copia de tus archivos y, desde el recovery, de la partición EFS.
2. Entra al recovery e instala el ZIP.
3. Si vienes de otra ROM o de la original: **Format Data**. Esto borra todo el contenido del teléfono.
4. Reinicia. El primer arranque tarda unos minutos.

**No instales con Odin el firmware completo G990EXXSPHZL1** solo para usar esta ROM: sube la revisión del bootloader y no se puede deshacer.

# Compilar
Necesitas Docker y unos 200 GB libres. En Windows, `dev/unica.ps1` compila dentro de un contenedor. En Ubuntu 24.04:

```bash
git clone --recurse-submodules https://github.com/JeisonCadenaC/Spidey-ROM.git
cd Spidey-ROM
source buildenv.sh r9s
unica make_rom -z
```

Crea tus propias claves de firma en `security/rom_platform.{pk8,x509.pem}` y `security/rom_ota.{pk8,x509.pem}`. Son privadas y nunca forman parte de este repositorio, así que una versión firmada con otras claves no se puede instalar encima sin formatear los datos.

Las notas técnicas (qué falló en Android 17 y cómo se arregló) están en [dev/NOTAS.md](dev/NOTAS.md).

# Créditos
Esta ROM existe gracias al trabajo de otras personas:

- **[salvogiangri](https://github.com/salvogiangri)** y los [colaboradores de UN1CA](https://github.com/salvogiangri/UN1CA/graphs/contributors): el sistema de compilación, el soporte original de `r9s`, KnoxPatch y la mayoría de las funciones
- **[Eend15](https://github.com/Eend15/Unofficial-Un1ca-9810)**: el port de UN1CA a Android 17 del que parte este proyecto
- **xfwdrev**: módulo de ChicletKernel y parches de Exynos 2100, y todas las personas detrás del [kernel](https://github.com/UN1CA/kernel_samsung_exynos2100)
- **[MonsterROM](https://github.com/devcore94/MonsterROM)**: la división de tipos de SELinux para Android 17
- **AuroraROM**: referencia para los arreglos de red y de 32 bits en esta generación de teléfonos
- **[malick186](https://github.com/malick186/S21-Ultra-5g-SM-G998B-Android-17-OneUI-9.5)**: referencia para VaultKeeper en el S21 Ultra
- **ExtremeXT, MDNSSKNGHT, Majaahh, Fede2782, DavidArsene, someone5678, HELLBOY017, KhunHtetzNaing, utkustnr, yagzie, ata-kaner, duhansysl, nhglong, ShaDisNX255**: autores de los módulos que se usan aquí (ver cada `module.prop`)
- **[3arthur6](https://github.com/3arthur6/BluetoothLibraryPatcher)**: BluetoothLibraryPatcher
- **Android Open Source Project**: el reproductor de la animación de arranque
- **Permanent Marker**, de Font Diner (Apache 2.0): la letra del título de la animación

Si tu trabajo está aquí y falta el crédito o está mal, abre un *issue* y se corrige.

# Licencia
Los scripts y parches están bajo la [GNU GPL v3.0](LICENSE), igual que UN1CA. El kernel está bajo GPL-2.0 y su código está enlazado arriba. Las apps, librerías, firmware y letras de Samsung y Google pertenecen a sus dueños y **no** están cubiertas por esta licencia. Las herramientas externas conservan la suya: [android-tools](https://github.com/nmeum/android-tools), [apktool](https://github.com/iBotPeaches/Apktool), [erofs-utils](https://github.com/sekaiacg/erofs-utils), [img2sdat](https://github.com/xpirt/img2sdat) y [platform_build](https://android.googlesource.com/platform/build/).

Samsung, Galaxy y One UI son marcas de Samsung Electronics. Android es una marca de Google LLC. Este proyecto es gratuito y no se vende.
