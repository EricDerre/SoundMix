#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Spike S4 com microfone real — o PC toca um trecho de cada música pelas caixas de som e o
# celular grava 12 s pelo microfone, gera a assinatura e consulta o Shazam (app s4_mic).
#
# Uso: S4_OUT=<pasta local> tool/run_phone_mic.sh [casos.tsv]
#   O som do PC precisa sair pelas caixas (não pelo fone), com o celular perto delas.
#   Variáveis: S4_DEVICE (serial do adb), S4_MEDIA (pasta das músicas; padrão develop/tmp)
set -u
DEV=${S4_DEVICE:-e617b6c70000}
PKG=dev.soundmix.spike.s4_mic
OUT=${S4_OUT:?defina S4_OUT com a pasta local dos resultados}
CASES=${1:-$(dirname "$0")/casos_celular.tsv}
MEDIA=${S4_MEDIA:-$(cygpath -u "$USERPROFILE")/develop/tmp}
REMOTE=/storage/emulated/0/Android/data/$PKG/files/out
mkdir -p "$OUT"

dsh() { MSYS_NO_PATHCONV=1 adb -s "$DEV" shell "$@" < /dev/null | tr -d '\r'; }

summary() {
  python -I -c "
import json, sys
sys.stdout.reconfigure(encoding='utf-8')
r = json.load(open(sys.argv[1], encoding='utf-8'))
ok = 'OK  ' if r.get('correct') else 'ERRO'
print(f\"   {ok} {r.get('title') or r.get('error') or 'nada reconhecido'} | aos {r.get('offsetSec')} s\"
      f\" | {r.get('rmsDb')} dBFS | assinatura {r.get('genMs')} ms | Shazam {r.get('respMs')} ms\")
" "$(cygpath -w "$1")"
}

# Lê os casos pelo descritor 3: adb e ffplay não podem consumir a lista pela entrada padrão.
while IFS=$'\t' read -r id src vol off file expect <&3; do
  [[ -z ${id:-} || $id == \#* ]] && continue
  expect=${expect%$'\r'}
  echo "== $id: fonte=$src volume_pc=$vol trecho=${off}s"
  dsh am force-stop $PKG
  pid=
  if [[ $vol != - ]]; then
    ffplay -nodisp -autoexit -loglevel error -ss "$off" -t 18 -volume "$vol" \
      "$(cygpath -w "$MEDIA/$file")" < /dev/null &
    pid=$!
    sleep 2
  fi
  args="--mode=record --id=$id --secs=12 --source=$src"
  [[ $expect != - ]] && args="$args --expect=${expect// /_}"
  dsh "am start -n $PKG/.MainActivity --es s4args '$args'" > /dev/null
  got=
  for _ in $(seq 1 45); do
    sleep 1
    if [[ $(dsh "test -f $REMOTE/$id.json && echo ok") == ok ]]; then got=1; break; fi
  done
  [[ -n $pid ]] && wait "$pid" 2> /dev/null
  if [[ -z $got ]]; then
    echo "   sem resultado em 45 s"
    continue
  fi
  dsh cat "$REMOTE/$id.json" > "$OUT/$id.json"
  MSYS_NO_PATHCONV=1 adb -s "$DEV" exec-out cat "$REMOTE/$id.wav" < /dev/null > "$OUT/$id.wav"
  summary "$OUT/$id.json"
  sleep 3 # intervalo educado entre consultas ao Shazam
done 3< "$CASES"
