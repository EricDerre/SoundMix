#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Spike S4 com microfone real, lado do PC — o celular toca um trecho de cada música pelo
# alto-falante (app s4_mic) e o PC grava 12 s pelo microfone (ffmpeg) e reconhece com o
# mesmo código Dart do celular (spikes/s4_shazam/bin/batch.dart).
#
# Uso: S4_OUT=<pasta local> tool/run_pc_mic.sh [casos_pc.tsv]
#   Variáveis: S4_DEVICE, S4_PC_MIC (nome do microfone no DirectShow),
#              S4_PHONE_VOL (volume de mídia do celular durante o teste, 0–15; padrão 11)
set -u
DEV=${S4_DEVICE:-e617b6c70000}
PKG=dev.soundmix.spike.s4_mic
OUT=${S4_OUT:?defina S4_OUT com a pasta local dos resultados}
CASES=${1:-$(dirname "$0")/casos_pc.tsv}
MIC=${S4_PC_MIC:-Grupo de microfones (Realtek(R) Audio)}
PHONE_MEDIA=/storage/emulated/0/Music/SoundMixTest
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$OUT"

dsh() { MSYS_NO_PATHCONV=1 adb -s "$DEV" shell "$@" < /dev/null | tr -d '\r'; }

# Volume de mídia do celular: sobe para o teste e volta ao valor de antes no fim.
VOL0=$(dsh cmd media_session volume --stream 3 --get | grep -o 'volume is [0-9]*' | grep -o '[0-9]*$')
restore() { [[ -n ${VOL0:-} ]] && dsh cmd media_session volume --stream 3 --set "$VOL0" > /dev/null; }
trap restore EXIT
dsh cmd media_session volume --stream 3 --set "${S4_PHONE_VOL:-11}" > /dev/null
echo "volume de mídia do celular: ${VOL0:-?} -> ${S4_PHONE_VOL:-11} (volta no fim)"

manifest=()
while IFS=$'\t' read -r id file off expect <&3; do
  [[ -z ${id:-} || $id == \#* ]] && continue
  expect=${expect%$'\r'}
  echo "== $id: celular toca $file a partir de ${off}s; PC grava 12 s"
  dsh am force-stop $PKG
  dsh "am start -n $PKG/.MainActivity --es s4args '--mode=play --file=$PHONE_MEDIA/$file --offset=$off --secs=17'" > /dev/null
  sleep 3
  wav=$(cygpath -m "$OUT/$id.wav") # C:/... : serve ao ffmpeg e ao JSON sem escapar barras
  ffmpeg -nostdin -hide_banner -loglevel error -f dshow -i "audio=$MIC" -t 12 -ac 1 -ar 16000 \
    -c:a pcm_s16le -y "$wav"
  manifest+=("{\"id\": \"$id\", \"file\": \"$wav\", \"expectTitle\": \"$expect\"}")
  sleep 3
done 3< "$CASES"

json="$OUT/pc_cases.json"
(IFS=,; echo "[${manifest[*]}]") > "$json"
echo "== reconhecendo no PC (mesmo código Dart do celular)"
(cd "$HERE/../../s4_shazam" && dart run bin/batch.dart "$(cygpath -w "$json")" "$(cygpath -w "$OUT/pc_results.json")")
