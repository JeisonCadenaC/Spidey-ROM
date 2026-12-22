#!/bin/bash
# Copia el código de /src (Descargas, solo lectura) a /work/UN1CA (volumen Linux)
# y ejecuta ahí el comando recibido con el target r9s cargado.
set -e

TREE=/work/UN1CA
SUBMODULES=(android-tools apktool erofs-utils img2sdat samloader signapk)

mkdir -p "$HOME" "$TREE"
git config --global --replace-all safe.directory '*'
# android-tools aplica sus parches con `git am`, que exige una identidad
git config --global user.name builder
git config --global user.email builder@localhost

EXCLUDES=(--exclude=/out --exclude=/.git/modules --exclude=/.git/config)
for s in "${SUBMODULES[@]}"; do
    EXCLUDES+=("--exclude=/external/$s")
done
rsync -a --delete "${EXCLUDES[@]}" /src/ "$TREE/"
[ -f "$TREE/.git/config" ] || cp /src/.git/config "$TREE/.git/config"

cd "$TREE"
# Los enlaces simbólicos no sobreviven siempre al paso por NTFS
git ls-files -s | awk '$1 == "120000"' | cut -f 2 | while IFS= read -r l; do
    [ -L "$l" ] || git checkout -q -- "$l"
done
git submodule update --init --recursive --jobs 6

# shellcheck disable=SC1091
source ./buildenv.sh r9s > /dev/null
exec "$@"
