#!/usr/bin/env bash
# Prende la versione più nuova del motore web (mkxp-z) e la mette in web/motore/.
#
# Il sito usa SEMPRE la copia in web/motore/, mai quella online: così il gioco
# non si rompe se chi fa il motore lo cambia. Lancia questo script solo quando
# serve davvero, prima sul ramo Prova_Componenti (pagina /gioca-componenti/), e
# porta la copia nuova su main solo dopo aver visto che il gioco parte.
#
#   bash Strumenti/aggiorna_motore.sh
#
# Per tornare indietro basta ripristinare web/motore/ da un commit precedente.
set -euo pipefail
URL="${1:-https://white-axe.github.io/mkxp-z-libretro-emscripten/nostalgist-knight-blade-howling-of-kerberos}"
DEST="$(cd "$(dirname "$0")/.." && pwd)/web/motore"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"
for f in mkxp-z_libretro.js mkxp-z_libretro.wasm; do
  curl -fL --retry 3 -o "$f" "$URL/$f"
done
# Corregge il blocco totale della pagina (vedi Strumenti/coreggi_motore.py)
python3 "$DEST/../../Strumenti/coreggi_motore.py" mkxp-z_libretro.wasm
sha256sum mkxp-z_libretro.js mkxp-z_libretro.wasm > SHA256SUMS
if cmp -s SHA256SUMS "$DEST/SHA256SUMS"; then
  echo "Il motore è già l'ultimo: non cambia niente."
  exit 0
fi
xz -9 mkxp-z_libretro.wasm
cp mkxp-z_libretro.js mkxp-z_libretro.wasm.xz SHA256SUMS "$DEST/"
echo "Motore aggiornato in web/motore/. Provalo su /gioca-componenti/ prima di metterlo su main."
