#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Teste de bateria do S3: SoundMix (mpv_audio_kit) × Musicolet tocando a mesma lista
# (Música/SoundMixTest/bateria) com a tela apagada, uma fase depois da outra:
#   repouso (nada tocando) → Musicolet → SoundMix (saída normal) → SoundMix (economia de energia)
#
# Em cada fase mede o tempo de CPU:
#   - do app;
#   - dos processos de mídia do Android (media.swcodec, media.extractor, audioserver);
#   - do aparelho inteiro (/proc/stat).
# Também guarda a estimativa de consumo do batterystats.
#
# ATENÇÃO: a 1ª rodada (27/11/2026) achou problemas a corrigir antes de rodar de novo.
# Detalhes em ../RESULTADOS.md.
#   - No HyperOS, o volume pelo `cmd media_session` não muda o alto-falante.
#   - O Musicolet toca no processo in.krosbits.musicolet:musicolet e não usa o media.swcodec.
#   - Falta medir o HAL de áudio.
#   - O batterystats não estima mAh neste celular.
#
# O celular fica no cabo, porque o adb precisa dele. O script avisa o Android que ele
# está "na bateria" (dumpsys battery unplug) para contabilizar o consumo; a carga real
# da bateria não entra na conta. O volume de mídia vai a 0 durante o teste e depois volta.
#
# Antes: abra o Musicolet, toque a pasta "bateria" com "repetir tudo" e pause.
# Uso: S3_OUT=<pasta local> scripts/battery.sh [minutos por fase, padrão 30]
#   S3_BASE_MIN (minutos de repouso, padrão 10), S3_DEVICE (serial do adb)
set -u
DEV=${S3_DEVICE:-e617b6c70000}
MIN=${1:-30}
BASE_MIN=${S3_BASE_MIN:-10}
OUT=${S3_OUT:?defina S3_OUT com a pasta local dos resultados}
SM=dev.soundmix.spike.s3_mpv_audio_kit
MC=in.krosbits.musicolet
MEDIA=/storage/emulated/0/Music/SoundMixTest
SMOUT=/storage/emulated/0/Android/data/$SM/files/out
REPORT="$OUT/bateria.tsv"
RUN=$(date +%H%M%S) # nome único dos JSONs do app (não reaproveita resultado antigo)
mkdir -p "$OUT"

dsh() { MSYS_NO_PATHCONV=1 adb -s "$DEV" shell "$@" < /dev/null | tr -d '\r'; }

# "pid tiques" (utime+stime, em tiques de 10 ms) de um processo pelo nome; vazio se não existe.
ticks() {
  local pid
  pid=$(dsh pidof "$1" | awk '{print $1}')
  [[ -z $pid ]] && return
  dsh cat "/proc/$pid/stat" | awk -v p="$pid" '{print p, $14 + $15}'
}

# "ocupado total" do aparelho inteiro (todos os núcleos), em tiques.
cpu_total() { dsh head -1 /proc/stat | awk '{b = $2 + $3 + $4 + $7 + $8; print b, b + $5 + $6}'; }

# Número que vem depois de "UID <id>:" na estimativa do batterystats (mAh).
uid_mah() { grep -m1 -E "^ +UID $2:" <<< "$1" | sed -E 's/^ +UID [^:]+: ([0-9.]+).*/\1/'; }

musicolet_state() {
  dsh dumpsys media_session | grep -A15 "package=$MC" | grep -m1 -o 'state=[A-Z_]*([0-9]*)'
}

restore() {
  [[ -n ${VOL0:-} ]] && dsh cmd media_session volume --stream 3 --set "$VOL0" > /dev/null
  dsh dumpsys battery reset > /dev/null
  echo "volume de mídia e estado da bateria restaurados"
}

# ---------------------------------------------------------------- conferências
[[ $(dsh dumpsys battery | grep -c 'USB powered: true') == 1 ]] || { echo "!!! o celular precisa estar no cabo USB"; exit 1; }
[[ $(dsh "ls $MEDIA/bateria | wc -l") -ge 7 ]] || { echo "!!! faltam as músicas em $MEDIA/bateria"; exit 1; }
if [[ $(dsh dumpsys media_session | grep -m1 -i 'Media button session is' | grep -c "$MC") != 1 ]]; then
  echo "!!! o Musicolet não é o app de mídia ativo: abra-o, toque a pasta \"bateria\" (repetir tudo) e pause"
  exit 1
fi
if [[ $(musicolet_state) == *PLAYING* ]]; then # o repouso precisa começar sem nada tocando
  dsh input keyevent KEYCODE_MEDIA_PAUSE
  sleep 2
fi
APPID_SM=$(dsh dumpsys package $SM | grep -m1 -o 'userId=[0-9]*' | grep -o '[0-9]*')
APPID_MC=$(dsh dumpsys package $MC | grep -m1 -o 'userId=[0-9]*' | grep -o '[0-9]*')

VOL0=$(dsh cmd media_session volume --stream 3 --get | grep -o 'volume is [0-9]*' | grep -o '[0-9]*$')
trap restore EXIT
dsh cmd media_session volume --stream 3 --set 0 > /dev/null
dsh dumpsys battery unplug > /dev/null
echo "volume de mídia ${VOL0:-?} -> 0 durante o teste; $BASE_MIN min de repouso + 3 fases de $MIN min"
printf 'fase\tminutos\tapp_s\tswcodec_s\textractor_s\taudioserver_s\tmidia_total_s\taparelho_s\taparelho_pct_1nucleo\tbatterystats_mAh\tapp_mAh\n' > "$REPORT"

# Mede uma fase: $1 = nome, $2 = minutos, $3 = pacote do app (ou -), $4 = uid do app (ou -)
measure() {
  local phase=$1 minutes=$2 app=$3 uid=$4
  local procs=(media.swcodec media.extractor audioserver)
  [[ $app != - ]] && procs=("$app" "${procs[@]}")
  local -A t0
  local p b0 tt0 b1 tt1
  for p in "${procs[@]}"; do t0[$p]=$(ticks "$p"); done
  read -r b0 tt0 < <(cpu_total)
  dsh dumpsys batterystats --reset > /dev/null
  local start=$SECONDS m
  for ((m = 1; m <= minutes; m++)); do
    sleep 60
    ((m % 5 == 0)) && echo "   $phase: $m/$minutes min"
  done
  local wall=$((SECONDS - start))
  read -r b1 tt1 < <(cpu_total)
  local -A sec
  for p in "${procs[@]}"; do
    local a=${t0[$p]} z
    z=$(ticks "$p")
    if [[ -n $a && -n $z && ${a%% *} == "${z%% *}" ]]; then
      sec[$p]=$(awk -v x="${a#* }" -v y="${z#* }" 'BEGIN {printf "%.1f", (y - x) / 100}')
    else
      sec[$p]="?" # o processo não existia ou reiniciou no meio
    fi
  done
  local stats drain appmah
  stats=$(dsh dumpsys batterystats | sed -n '/Estimated power use/,/^ *$/p')
  drain=$(grep -m1 -o 'Computed drain: [0-9.]*' <<< "$stats" | grep -o '[0-9.]*$')
  appmah=-
  [[ $uid != - ]] && appmah=$(uid_mah "$stats" "u0a$((uid - 10000))")
  local appsec=${sec[$app]:--}
  local media
  media=$(awk -v a="${appsec/[?-]/0}" -v b="${sec[media.swcodec]/\?/0}" -v c="${sec[media.extractor]/\?/0}" \
    -v d="${sec[audioserver]/\?/0}" 'BEGIN {printf "%.1f", a + b + c + d}')
  local busy pct
  busy=$(awk -v x="$b0" -v y="$b1" 'BEGIN {printf "%.1f", (y - x) / 100}')
  pct=$(awk -v s="$busy" -v w="$wall" 'BEGIN {printf "%.2f", s / w * 100}')
  printf '%s\t%.1f\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$phase" "$(awk -v w="$wall" 'BEGIN {print w / 60}')" \
    "$appsec" "${sec[media.swcodec]}" "${sec[media.extractor]}" "${sec[audioserver]}" "$media" "$busy" "$pct" \
    "${drain:-?}" "${appmah:-?}" | tee -a "$REPORT"
}

# ---------------------------------------------------------------- fases
dsh am force-stop $SM
dsh input keyevent KEYCODE_SLEEP
echo "== repouso ($BASE_MIN min, tela apagada, nada tocando)"
measure repouso "$BASE_MIN" - -

echo "== Musicolet ($MIN min)"
dsh input keyevent KEYCODE_MEDIA_PLAY
sleep 8
echo "   estado do Musicolet: $(musicolet_state)"
dsh input keyevent KEYCODE_SLEEP
measure musicolet "$MIN" $MC "${APPID_MC:--}"
echo "   estado do Musicolet no fim: $(musicolet_state)"
dsh input keyevent KEYCODE_MEDIA_PAUSE
sleep 60

for output in normal powersave; do
  echo "== SoundMix, saída $output ($MIN min)"
  dsh am force-stop $SM
  dsh "am start -n $SM/.MainActivity --es s3args '--mode=battery --media=$MEDIA --output=$output --minutes=$((MIN + 1)) --out=$SMOUT/bateria_${output}_$RUN.json'" > /dev/null
  sleep 10
  dsh input keyevent KEYCODE_SLEEP
  measure "soundmix_$output" "$MIN" $SM "${APPID_SM:--}"
  # O app para sozinho 1 min depois (e grava o JSON com as travadas e a CPU dele).
  for _ in $(seq 1 18); do
    sleep 10
    [[ $(dsh "test -f $SMOUT/bateria_${output}_$RUN.json && echo ok") == ok ]] && break
  done
  dsh cat "$SMOUT/bateria_${output}_$RUN.json" > "$OUT/bateria_$output.json"
  dsh am force-stop $SM
  sleep 60
done

echo "== resumo"
column -t -s $'\t' "$REPORT" 2> /dev/null || cat "$REPORT"
