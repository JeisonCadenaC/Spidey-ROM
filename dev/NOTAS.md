# Spidey-ROM: One UI 9 para el S21 FE Exynos (SM-G990E, `r9s`)

## Decisiones

- Base: rama `Seventeen` de Eend15 (44557ca7), un fork de UN1CA ya adaptado a Android 17, sin lo específico
  del S9/Note9 y con el soporte `r9s`/`exynos2100` de UN1CA (0c2ea1d6).
- Donante: Galaxy S24 FE (SM-S721B, SSI `essi`), One UI 9. Se eligió en lugar del S25 FE porque los parches
  de la base están hechos contra ese firmware. El S24+ (SM-S926B) solo aporta el tono de color adaptable.
- Kernel, vendor y odm: siempre del firmware de SM-G990E o ChicletKernel. Nunca del donante ni de AuroraROM.
- Respaldo: UN1CA 3.2.1 (One UI 8), que es lo que lleva hoy el teléfono.
- El cifrado de datos y SELinux enforcing se mantienen (MonsterROM desactiva ambos; no se copia).

## Funciones del S26 Ultra

- **Ya incluido:** Now Brief (`Moments`, lo añade `unica/mods/paradigm`), `SamsungAiCore`, `PhotoEditor_AIFull`,
  `SamsungSmartSuggestions`, Intérprete y `CallAssistant`. El usuario confirmó Now Brief en el teléfono.
- Pendiente: comparar con el firmware del S26 Ultra (SM-S948B) qué falta de verdad.

- Objetivo: Now Brief (`Moments`), Galaxy AI (`SamsungAiCore`, `PhotoEditor_AIFull`), galería, teclado y Ajustes.
- Primero ver qué trae ya el S24 FE con One UI 9. Del S26 Ultra solo lo que falte, y del firmware oficial
  (SM-S948B), no de AuroraROM.
- Ajustes se queda el del donante: va ligado a `framework-res` y `services.jar`, y es el que llevan los parches.
- Se mantienen todas las funciones propias de UN1CA (`unica/mods/settings`): capturas en apps con bandera segura,
  ocultar la detección de capturas, etc. Comprobar una por una en el teléfono.
- Información de batería de la UE (salud, ciclos, fabricación, primer uso): la activa `unica/mods/settings`. El teléfono
  ya guarda salud y primer uso; su autenticación de batería da `false`, así que hay que revisar si Ajustes la exige.
- Lo que depende de la NPU o de Gemini Nano (`AICore`) puede no funcionar en el Exynos 2100.

## Nombre y firma

- Nombre, autor y versión: `unica/configs/version.sh`. Los créditos de UN1CA y Eend15 se conservan en el instalador.
- Claves propias (CN=JeisonCadenaC): `security/rom_platform.*` (apps de sistema) y `security/rom_ota.*` (ZIP).
  Git las ignora. Los `.pk8` son privados: guardar copia y no publicarlos. Si se pierden o cambian, la siguiente
  versión no se podrá instalar encima sin formatear datos.

## Avisos

- No flashear con Odin el firmware completo G990EXXSPHZL1: sube la revisión del bootloader
  (el teléfono tiene G990EXXSIGYI3) y no se puede volver atrás. Aquí solo se usan vendor y system.

## Firmware (Samsung, 2026-12-21)

| Uso | Modelo/CSC | Versión |
|---|---|---|
| Destino | SM-G990E/THL | G990EXXSPHZL1 |
| Donante One UI 9 | SM-S721B/EUX | S721BXXSHEZL2 |
| Tono de color adaptable | SM-S926B/EUX | la más reciente |

## Android 17 sobre el vendor del S21 FE

- El donante es solo de 64 bits y el vendor usa HAL de 32 bits. `platform/exynos2100/patches/compat32` repone
  el linker y Bionic dentro del APEX `runtime` y las librerías necesarias en `/system/lib`, todo del firmware
  oficial de SM-G990E. AuroraROM usa el mismo diseño.
- El `libbinder` de 32 bits del S21 FE ya usa los mismos códigos de `IServiceManager` que Android 17: no se parchea.
- `ueventd.rc` debe estar en `/vendor/etc` (así lo hacen AuroraROM y MonsterROM).
- VaultKeeper: en el port del S21 Ultra (malick186) el PIN no abría los datos hasta reponer las librerías HIDL
  originales.
- El parche de capacidades del zygote de MonsterROM no hace falta: ChicletKernel llega a la capacidad 40.
- Bibliotecas: las que piden los binarios de vendor están en el propio vendor, en `/system` o en el APEX VNDK v30.
- VINTF: con SDK distintos hace falta `target/r9s/vintf/compatibility_matrix.device.xml`.
- SELinux: el vendor es 30.0 y Android 17 ya no trae ese mapping; sin él `init` no puede crear la política y reinicia.
  `platform/exynos2100/patches/selinux` repone los de Samsung, añade los tipos nuevos (parche de MonsterROM) y quita
  del vendor una etiqueta duplicada (`/bus/usb/devices`). Para probar la política sin teléfono hace falta `secilc` 3.12
  o posterior (Debian sid), con `-m -M true -G -N -c 31`.
- Red (BPF): Android 17 pide kernel 5.10 y ChicletKernel es 5.4; sin arreglo, `init` reinicia con `bpfloader-failed`.
  `platform/exynos2100/patches/netbpf` corrige `netbpfload` dentro del APEX `tethering` para que cargue los programas
  de 5.4 y apaga dos avisos de acceso a red local que necesitan 5.10. Son los mismos cambios que lleva AuroraROM.
  Si el donante pasa a 37.1 o posterior, `netbpfload` tiene además un control de kernel 5.15.
- Las funciones para modificar un APEX están en `scripts/utils/apex_utils.sh` (antes, dentro del parche de Bluetooth).

## Fallos del primer arranque

- Reinicio en el primer logo: `/dev/ion failed: Permission denied` y SurfaceFlinger aborta. Android 17 ya no etiqueta
  `/dev/ion`, que es de donde el gralloc de Exynos saca la memoria. Lo repone `platform/exynos2100/patches/selinux`.
- `Signature mismatch` de `android.uid.system` en `system_server`: `security/rom_platform.x509.pem` tiene saltos de
  línea de Windows, `base64 -d` paraba en el primero y `services.jar` guardaba solo 48 bytes del certificado.
  `unica/patches/signature` ahora quita también los `\r`.
- Con `ro.control_privapp_permissions=enforce`, una app de `priv-app` sin su XML de permisos impide arrancar. Las listas
  de limpieza borraban el XML de 4 apps de telemetría, pero no la app: Samsung cambia el número de la carpeta
  (`DiagMonAgent95` → `97`). Revisar esos números cada vez que cambie el donante.

## Fallos ya con el sistema arrancado (primer arranque completo: 2026-12-22)

- Bluetooth se cierra (`vaultkeeper@2.0.so not found ... in namespace com_android_bt`): el APEX `com.android.bt` llega a
  las librerías de `/system` por enlaces simbólicos en su `lib64`. El `libvkmanager.so` HIDL necesita dos enlaces más;
  los añade `unica/patches/bluetooth`.
- NFC se cierra (`NoSuchMethodError: doEnableDiscovery`): Android 17 trae todo el NFC en el APEX `nfcservices` y las
  `libnfc_*` antiguas de `/system` se cargaban en su lugar. `unica/patches/nfc` ya no las copia y ajusta en Ajustes la
  posición de la antena (S24 FE: 4, S21 FE: 1). Sin probar: funciones extra de NXP (`libnfc_vendor_extn.so`).
- SIM: SELinux impedía a `secril_config_svc` escribir `ro.telephony.sim_slots.count`; permitido en `patches/selinux`.
- Al terminar el arranque se corta ADB: hay que activar la depuración USB en Ajustes.
- Comprobado en el teléfono el 2026-12-22: Bluetooth y NFC encendidos y sin cierres, 2 ranuras de SIM (sin probar con SIM).

## Fallos con PIN y uso real (2026-12-22, la 1.0.0 publicada los tiene)

- **El PIN se acepta pero los datos no se abren** («Iniciando teléfono», Ajustes sin cuentas). En equipos lanzados con
  Android 11 o menos, `LockSettingsService.unlockCeStorage` manda a vold la ficha de Gatekeeper. El vold del donante
  no usa fichas y la rechaza con -22 («Vold doesn't use auth tokens…») antes de probar la clave, así que los datos no
  se dañan. Sin PIN no pasa, por eso no salió en las pruebas. Arreglo: `platform/exynos2100/patches/vold_token`.
- **Las apps no abren, todo se congela y vuelve al logo.** El zygote nativo de Android 17 (`zygote_next`) quita a cada
  hijo todas las capacidades que conoce, incluidas PERFMON, BPF y CHECKPOINT_RESTORE (38 a 40), que no existen en el
  kernel 5.4. `prctl(PR_CAPBSET_READ)` devuelve EINVAL, `cap_within_bound` lo da como error y el hijo se cierra
  (`child_process.rs`, «Failed to check capability bound»). `AppZygote` lo espera 60 s o más con el hilo
  `ActivityManager:procStart` ocupado y el watchdog reinicia `system_server`. Arreglo:
  `platform/exynos2100/patches/native_zygote`.
- El cuelgue se vio en los registros (02:49, 03:39 y 03:48); la muerte del hijo se dedujo del código y del binario, no
  quedó registrada.
- Comprobado el 2026-12-22: con el arreglo, el PIN abre los datos que ya estaban, sin formatear. Repetido tras un
  segundo reinicio. Falta usar Chrome sin cuelgues.
- OrangeFox se cayó dos veces al instalar (`Unrecoverable System MMU Fault` del controlador de pantalla). Al reintentar,
  el instalador reanudó desde `/cache/recovery/last_command` y dejó 41 archivos dañados. Tras una caída hay que borrar
  ese archivo antes de reinstalar.
- **Los videos repiten los primeros fotogramas y el audio sigue** (estados de WhatsApp, TikTok). Sin valor en
  `debug.hwui.renderer`, el `libhwui` original del G990E elige OpenGL y el del donante, Vulkan. Con Vulkan y el
  controlador Mali r38, los videos comprimidos (SBWC) dibujados dentro de la app (TextureView) no se refrescan. Con
  varios decodificadores abiertos no se comprime y el fallo desaparece. Comprobado con el mismo estado: Vulkan falla,
  OpenGL va bien. `ro.hwui.use_vulkan` no sirve, `libhwui` no la lee. Arreglo: `platform/exynos2100/patches/hwui_opengl`.
  El interruptor de Vulkan de los ajustes de la ROM hace volver el fallo.
- **La 1.0.0 se publicó desde una compilación `--debug`**: ADB sin autorización (`ro.adb.secure=0`), ADB al arrancar,
  registro del kernel y `persist.log.semlevel=0xFFFFFFFF` (unas 1500 líneas por segundo). Una versión pública se compila
  siempre sin `--debug`. Comprobarlo en los `build.prop` antes de publicar.
- ADB no responde con la pantalla apagada: el teléfono está dormido, no colgado.

## Cambios de la 1.0.2

- **Cámara negra:** `camera-feature.xml` venía del S24 FE y pedía a la cámara frontal 3024x2268, que el sensor del S21 FE no
  ofrece (`secondPicCbImgSize ... is not available`). La app la reabre siempre y por eso la trasera también sale negra.
  `target/r9s/camera/camera-feature.xml` usa los tamaños que anuncia el HAL y quita 50 MP, 8K y otros modos que no existen.
  Duda: los modos frontales 21:9 siguen con foto de 4000x1716, que no está en la lista de esa cámara.
- **Google Fotos, Play Integrity, juegos:** Android 17 impide cambiar campos `static final` por reflexión a las apps con SDK 37
  (`Cannot set public static final field`). `unica/patches/build_fields` les quita `final` a los 13 campos que usan esos módulos.
- **Borrador de audio en vivo:** faltaba `voice_boost` en `SEC_FLOATING_FEATURE_AUDIO_CONFIG_SOUNDALIVE_VERSION` y, sobre todo,
  `SEC_FLOATING_FEATURE_AUDIO_CONFIG_MULTISOURCE_SEPARATOR`: SystemUI (`QpRune.QUICK_DYNAMIC_TILE_AUDIO_ERASER`) exige que no esté
  vacía y `AI_VERSION` >= 20261. `paradigm` se la saltaba cuando el firmware de origen ya trae las librerías. También la leen
  Galería, el reproductor de video, el asistente de llamadas y Ajustes. El botón pide cuenta Samsung y no sale con UHQ activo.
- Esta versión no se compiló desde cero: se cambiaron 4 archivos de `system` en el ZIP de la 1.0.1 y se rehízo la partición
  (mismas opciones de EROFS, firma AVB con la clave de prueba, sin FEC). Con el proyecto se obtienen los mismos cambios.
- **Rodear para buscar:** el gesto y la captura funcionan; se para la app de Google (17.86.10), cuyo hilo principal no sigue
  después de `Attempting to read proto before initialized, please don't deadlock!`. Causa sin confirmar.
- **Capturas en Instagram:** no es detección, es bloqueo. `unica_secure_ss` solo quita `FLAG_SECURE` de las ventanas, pero
  Instagram protege el `SurfaceView` donde muestra la foto o el video, y `WmScreenshotController.screenshot` devuelve
  `Failed to take screenshot with contains secure layers`. Lo corrige `0006-Capture-secure-layers-when-secure-windows-are-disabled.patch`
  (entra en la 1.0.3). Probado en el teléfono el 2026-12-24: la captura sale. No cubre la grabación de pantalla ni el contenido con DRM.

## Para la 1.0.3

- Capturas de contenido protegido dentro de las apps (parche `0006` de `services.jar`), probado. Al publicar, quitar de los fallos
  conocidos la línea de las capturas en Instagram (notas de la versión y XDA).
- Para probar un cambio en `system` no hace falta el ZIP completo: se rehace la partición con el mismo número de bloques y se
  instala un ZIP que solo escribe los que cambian (48 MB, 13 s), comprobando la partición antes y después. Si se monta con
  overlay, la carpeta raíz necesita su etiqueta `u:object_r:rootfs:s0`; sin ella puede no arrancar.

## Pendiente de investigar

- `system_server_watchdog` el 2026-12-22 a las 01:31 (aviso previo a las 01:30:17), con la ROM anterior a la animación.
- Se leen con `adb shell dumpsys dropbox --print system_server_watchdog`. Desde la 1.0.1 no hay ninguno, ni `SYSTEM_TOMBSTONE`.
- OrangeFox tuvo un fallo de kernel (`KPON`) a mitad de una instalación; el reintento terminó bien. Comparar siempre el
  SHA-256 de la partición antes de reiniciar.

## Próximos pasos

### 1. Root sin tocar el kernel (Camino A, elegido para empezar)

- La guía de XDA (KernelSU Next + SUSFS) es para OnePlus. KernelSU y SUSFS son parches **dentro del kernel**
  y ChicletKernel solo se publica en variante `VANILLA` (comprobado en todas las versiones, v6.2–v7): no hay
  build con KSU/SUSFS para `r9s`. Esa guía tal cual no se puede seguir aquí.
- En Samsung el root se hace con **Magisk** (parchear `boot.img`, sin tocar el kernel). Encima:
  **Zygisk + Shamiko** (oculta el root, hace el papel de SUSFS) **+ PlayIntegrityFix + TrickyStore (SIN keybox)
  + LSPosed + HideMyApplist**.
- Da: root, Play Store «certificado», integridad **básica** (banca, RCS, Revolut) y root oculto.
  **No da Google Wallet para pagar**: eso necesita integridad fuerte, que depende de un keybox (descartado,
  son claves filtradas que Google anula).
- Camino B (si algún día quiere la guía al pie de la letra): compilar ChicletKernel desde su código con
  KernelSU-Next + SUSFS. Varias horas y riesgo de brickear; tampoco da Wallet. Pendiente de decisión.
- Necesita el teléfono conectado con depuración USB. Aprovechar para leer el cuelgue `system_server_watchdog`
  de arriba.

### 2. Sistema de OTA propio (lanzar mis actualizaciones)

- UN1CA Updates se quitó del repositorio el 2026-12-22 (módulo `choidujour` y su enlace en Ajustes): es una app cerrada,
  solo para las versiones oficiales de UN1CA. Spidey-ROM nunca la llevó instalada. No usarla ni adaptarla.
- Hace falta una app propia y sencilla: leer un `updates.json` del repo (versión, fecha, cambios, enlace y SHA-256),
  descargar, comprobar la firma con el certificado `rom_ota` y pasar el ZIP a OrangeFox.
- Para OTA incrementales, guardar los `target_files` de cada versión. El de la 1.0.0 tiene los dos fallos graves.

## Animación de arranque (Grafiti)

- `bootsamsung.qmg` es un formato que solo Samsung sabe generar. `unica/mods/bootanim` cambia el reproductor por el de
  Android 17 (GSI oficial CP2A.260605.012), que lee `/system/media/bootanimation.zip`.
- Los fotogramas salen de `dev/bootanim/render.py`. El bucle son 18 imágenes y una pausa, para gastar poca memoria.
- Probada en un arranque real el 2026-12-22. La de apagado está sin comprobar.
- El dibujo ASCII del instalador está en `unica/banner.txt` (máximo 40 columnas).

## Parches rehechos para S721BXXSHEZL2

- SBM (Bluetooth), Blockchain, MPOS, SDK mínimo de apps y umbrales de Wi-Fi: mismos cambios, en versión mínima.
- VaultKeeper en `libbluetooth_jni.so`: misma comprobación, el patrón ahora es `88d6523948050037`.
- Ajustes de HDR y mDNIe por hardware: no se aplican con SDK 37, el donante ya se comporta así.
- SDHMS está ofuscada: las clases de la política DVFS son `c4/c` y `k4/e`. Cambian con cada versión.
- Pendiente (no afecta al arranque): el donante anuncia Wi-Fi de 6 GHz y el S21 FE no lo tiene.

## Instalador

- Escribe `boot`, `dtbo`, `vendor_boot` y las particiones lógicas. No toca recovery (OrangeFox), bootloader ni módem:
  se quitó ese paso de UN1CA porque el teléfono ya tiene G990EXXSIGYI3, y el ZIP se niega a instalarse con otra versión.
- Hay que formatear datos al venir de otra ROM.

## Compilar

`dev\unica.ps1` compila en Docker; el árbol y la salida viven en el volumen `un1ca-r9s`, no en esta carpeta.

### Reinicio del 24 dic 2026 (1.0.2), por el micrófono de activación por voz

El teléfono se reinició a las 17:46 al pasar de la cámara trasera a la frontal. El arranque siguiente dice
`RESET CAUSE - WATCHDOG RESET` y guarda la última línea del kernel:
`debug-snapshot dss: Caller: vts_error_handler+0x140/0x540 [snd_soc_samsung_vts], WDTRESET right now!`.
VTS es el chip que escucha "Hey Google" y "Hi Bixby". Al cambiar de cámara, los dos modelos se pararon y se
rearmaron varias veces en un segundo (dos en 2 ms, justo antes del corte). La app Cámara también escuchaba
con su propia orden de voz. Los tamaños de la cámara eran iguales que en la apertura que salió bien 18 s antes.

Demostrado: quién pidió el reinicio. Sin demostrar: que lo provoquen los rearmes seguidos, y que baste con
apagar una de las dos activaciones. El kernel es el mismo de la 1.0.1.
