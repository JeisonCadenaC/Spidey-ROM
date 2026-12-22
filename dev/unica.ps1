# Ejecuta un comando de UN1CA para el S21 FE Exynos (r9s) dentro del contenedor.
#   .\dev\unica.ps1 ./scripts/build_dependencies.sh
#   .\dev\unica.ps1 ./scripts/make_rom.sh --build-rom-zip
#   .\dev\unica.ps1 bash
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent

docker build -q -t un1ca-r9s $PSScriptRoot | Out-Null
if ($LASTEXITCODE) { exit $LASTEXITCODE }

# --privileged: extract_fw monta las particiones con mount/fuse
$tty = if ([Console]::IsInputRedirected) { @() } else { @('-it') }
docker run --rm @tty --privileged -v "${repo}:/src:ro" -v un1ca-r9s:/work un1ca-r9s @args
exit $LASTEXITCODE
