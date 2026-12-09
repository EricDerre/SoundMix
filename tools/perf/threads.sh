#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Tempo de CPU e acordadas por thread de um app de música no celular, com a tela
# apagada: primeiro tocando, depois pausado (o método do spike S3, para o app real).
#
# Antes de rodar: o app tem de estar tocando (ou com uma fila pausada que a tecla
# "tocar" retome) e ser a sessão de mídia que recebe as teclas. Com o celular no
# cabo, mede tempo de CPU, não energia (o celular não dorme no cabo).
#
# Uso (Git Bash, com tools/dev-env.sh carregado):
#   PERF_OUT=<pasta local> tools/perf/threads.sh [s tocando] [s pausado]
#   Padrão: 120 s tocando, 60 s pausado.
#   PERF_PKG: pacote (padrão io.github.ericderre.soundmix);
#   PERF_PROC: nome do processo, se for outro (o Musicolet toca em
#     in.krosbits.musicolet:musicolet);
#   PERF_VOL: volume do alto-falante durante o teste (padrão 1; no fim, volta ao de antes);
#   PERF_DEVICE: serial do adb (só com mais de um aparelho ligado).
# O resultado só tem números e nomes de threads, nunca nomes de músicas.
set -u
DEV=${PERF_DEVICE:-}
PKG=${PERF_PKG:-io.github.ericderre.soundmix}
PROC=${PERF_PROC:-$PKG}
PLAY_S=${1:-120}
PAUSE_S=${2:-60}
OUT=${PERF_OUT:?defina PERF_OUT com a pasta local dos resultados}
mkdir -p "$OUT"

dsh() { MSYS_NO_PATHCONV=1 adb ${DEV:+-s "$DEV"} shell "$@" < /dev/null | tr -d '\r'; }

# Volume do alto-falante. No HyperOS, `cmd media_session volume --set` muda o
# dispositivo "default", e não o alto-falante: as teclas de volume mudam o alto-falante.
speaker_vol() { dsh dumpsys audio | grep -A8 -E '^- STREAM_MUSIC:' | grep -oE '2 \(speaker\): [0-9]+' | grep -oE '[0-9]+$'; }
set_speaker_vol() {
  local want=$1 v i
  for ((i = 0; i < 25; i++)); do
    v=$(speaker_vol)
    [[ -z $v ]] && return 1
    ((v == want)) && return 0
    if ((v < want)); then dsh input keyevent KEYCODE_VOLUME_UP; else dsh input keyevent KEYCODE_VOLUME_DOWN; fi
    sleep 0.7
  done
  return 1
}

# Só o estado da sessão (PLAYING, PAUSED...), sem título nem artista.
state() { dsh dumpsys media_session | grep -A15 "package=$PKG" | grep -m1 -oE 'state=[A-Z_]+\([0-9]+\)' | head -1 | cut -d'(' -f1; }
screen() { dsh dumpsys power | grep -m1 -oE 'mWakefulness=[A-Za-z]+' | cut -d= -f2; }
pid_of() { dsh ps -A -o PID,NAME | awk -v n="$PROC" '$2 == n { print $1; exit }'; }

# Uma linha por thread: tid|nome|ns rodando|vezes que entrou na CPU
snapshot() {
  dsh "cd /proc/$1/task && for t in *; do echo \"\$t|\$(cat \$t/comm)|\$(cat \$t/schedstat)\"; done 2> /dev/null" |
    awk -F'|' 'NF >= 3 { split($3, g, " "); print $1 "|" $2 "|" g[1] "|" g[3] }'
}

# Tiques (utime + stime, em 10 ms) de um processo pelo pid.
ticks() { dsh cat "/proc/$1/stat" | awk '{ s = $0; sub(/^.*\) /, "", s); split(s, f, " "); print f[12] + f[13] }'; }

# Tiques do audioserver e do HAL de áudio: "nome tiques" por linha.
sys_ticks() {
  local n p
  for n in audioserver android.hardware.audio.service; do
    p=$(dsh pidof $n | awk '{print $1}')
    [[ -n $p ]] && echo "$n $(ticks "$p")"
  done
}

pct() { awk -v a="$1" -v b="$2" -v s="$3" 'BEGIN { printf "%.2f", (b - a) / s }'; } # tiques → % de 1 núcleo

# Compara dois retratos: % de um núcleo e acordadas/s por thread e por grupo de nome.
report() { # $1 = antes, $2 = depois, $3 = segundos
  awk -F'|' -v secs="$3" '
    NR == FNR { run[$1] = $3; sl[$1] = $4; next }
    {
      r = ($1 in run) ? $3 - run[$1] : $3; n = ($1 in sl) ? $4 - sl[$1] : $4
      if (r <= 0 && n <= 0) next
      grp = $2; gsub(/[0-9]+/, "#", grp)
      p = r / (secs * 1e9) * 100; w = n / secs
      tot += p; totw += w; gp[grp] += p; gw[grp] += w; gc[grp]++
      printf "T|%s|%.2f|%.1f|%s\n", $2, p, w, ($1 in run) ? "" : " (nova)"
    }
    END {
      for (g in gp) printf "G|%s|%.2f|%.1f|%d\n", g, gp[g], gw[g], gc[g]
      printf "S|%.2f|%.1f\n", tot, totw
    }' "$1" "$2" > "$2.rep"
  echo "   por grupo de thread (% de 1 núcleo, acordadas/s, threads):"
  grep '^G|' "$2.rep" | sort -t'|' -k3 -gr | head -15 |
    awk -F'|' '{ printf "     %-20s %6.2f%%  %7.1f/s  %d\n", $2, $3, $4, $5 }'
  grep '^S|' "$2.rep" | awk -F'|' '{ printf "   soma das threads vivas: %.2f%% de 1 núcleo, %.1f acordadas/s\n", $2, $3 }'
}

# ---------------------------------------------------------------- preparação
VOL0=$(speaker_vol)
cleanup() {
  dsh input keyevent KEYCODE_WAKEUP
  if [[ -n ${VOL0:-} ]] && set_speaker_vol "$VOL0"; then echo "volume do alto-falante de volta a $VOL0"; fi
}
trap cleanup EXIT
set_speaker_vol "${PERF_VOL:-1}" || echo "!!! não consegui ajustar o volume do alto-falante"
echo "volume do alto-falante: ${VOL0:-?} -> $(speaker_vol) durante o teste"

PID=$(pid_of)
[[ -z $PID ]] && { echo "!!! o processo $PROC não está rodando"; exit 1; }
[[ $(state) == state=PLAYING ]] || dsh input keyevent KEYCODE_MEDIA_PLAY
sleep 3
[[ $(state) == state=PLAYING ]] || { echo "!!! $PKG não está tocando ($(state))"; exit 1; }
dsh input keyevent KEYCODE_SLEEP
sleep 30
echo "processo $PROC pid $PID; tela: $(screen); sessão: $(state)"

# ---------------------------------------------------------------- tocando
snapshot "$PID" > "$OUT/tocando0.txt"
a0=$(ticks "$PID")
s0=$(sys_ticks)
sleep "$PLAY_S"
snapshot "$PID" > "$OUT/tocando1.txt"
a1=$(ticks "$PID")
s1=$(sys_ticks)
echo "== tocando, tela apagada ($PLAY_S s) — tela: $(screen); sessão: $(state)"
echo "   processo (tiques): $(pct "$a0" "$a1" "$PLAY_S")% de 1 núcleo"
while read -r n t; do
  echo "   $n: $(pct "$(grep "^$n " <<< "$s0" | cut -d' ' -f2)" "$t" "$PLAY_S")% de 1 núcleo"
done <<< "$s1"
report "$OUT/tocando0.txt" "$OUT/tocando1.txt" "$PLAY_S"

# ---------------------------------------------------------------- pausado
dsh input keyevent KEYCODE_MEDIA_PAUSE
sleep 15
snapshot "$PID" > "$OUT/pausado0.txt"
b0=$(ticks "$PID")
sleep "$PAUSE_S"
snapshot "$PID" > "$OUT/pausado1.txt"
b1=$(ticks "$PID")
echo "== pausado, tela apagada ($PAUSE_S s) — tela: $(screen); sessão: $(state)"
echo "   processo (tiques): $(pct "$b0" "$b1" "$PAUSE_S")% de 1 núcleo"
report "$OUT/pausado0.txt" "$OUT/pausado1.txt" "$PAUSE_S"
