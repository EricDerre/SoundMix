#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Spike S7 — roda cenários da tela de bloqueio no celular, pelo adb.
#
# Uso: S7_OUT=<pasta local> tool/run_case.sh <nome> <modo> <ui> <saw> <m10020> <m10021> <fsi> [<nome> ...]
#   modo: overlay | overlay_on | fsi | fsi_on | none       ui: native | flutter
#   saw    ("Aparecer sobre outros apps"):                  allow | default
#   m10020 (Xiaomi: "Mostrar na tela de bloqueio"):         allow | ignore | - (não mexe)
#   m10021 (Xiaomi: "Abrir janelas em segundo plano"):      allow | ignore | - (não mexe)
#   fsi    (notificações de tela cheia, modo do uid):       allow | ignore | - (não mexe)
#   Variáveis: S7_DEVICE (serial do adb), S7_SHOT_ALWAYS=1 (captura sempre; só no emulador)
#
# Cada cenário abre o app (toca a faixa de teste quase sem som), volta para a tela
# inicial, apaga a tela, acende e registra o que apareceu. Com bloqueio seguro
# (PIN/digital), a pessoa desbloqueia o celular entre um cenário e outro: o script
# espera até ~3 min.
set -u
DEV=${S7_DEVICE:-e617b6c70000}
PKG=dev.soundmix.spike.s7_lockscreen
OUT=${S7_OUT:?defina S7_OUT com a pasta local dos resultados}
MEDIA=/storage/emulated/0/Music/SoundMixTest/s3-media/formats/fade.opus
APPLOG=/storage/emulated/0/Android/data/$PKG/files/out/s7.log
export MSYS_NO_PATHCONV=1
mkdir -p "$OUT"

ad() { adb -s "$DEV" "$@"; }
dsh() { adb -s "$DEV" shell "$@" | tr -d '\r'; }
keyguard() { dsh dumpsys window policy | grep -E '^\s+(showing|occluded)=' | tr -d ' ' | paste -sd' ' -; }
wakefulness() { dsh dumpsys power | grep -o -m1 'mWakefulness=[A-Za-z]*'; }
s7resumed() {
  local r
  r=$(dsh dumpsys activity activities | grep -E 'ResumedActivity' | grep -o "$PKG/\.[A-Za-z]*" | sort -u | paste -sd' ' -)
  echo "${r:-nenhuma do S7}"
}
# Só identifica janelas do S7; o resto vira uma descrição genérica (privacidade).
focus() {
  local f
  f=$(dsh dumpsys window | grep -m1 'mCurrentFocus=')
  case "$f" in
    *"$PKG"*) echo "$f" | grep -o -m1 "$PKG/[A-Za-z0-9_.]*" | sed -E 's|/.*\.|/.|' ;;
    *NotificationShade*) echo "tela de bloqueio do sistema" ;;
    *null*) echo "nenhuma janela" ;;
    *) echo "outro app" ;;
  esac
}

SECURE=$(dsh dumpsys window policy | grep -m1 -E '^\s+secure=' | tr -d ' ')

wait_unlocked() {
  local i=0
  while :; do
    if [[ $(wakefulness) == *Awake* && $(keyguard) == *showing=false* ]]; then return 0; fi
    if [[ $SECURE == secure=false ]]; then
      # Bloqueio só de deslizar (emulador): dá para tirar pelo adb.
      [[ $(wakefulness) == *Awake* ]] || ad shell input keyevent KEYCODE_WAKEUP
      ad shell wm dismiss-keyguard
      sleep 1
      continue
    fi
    if (( i % 15 == 0 )); then
      echo ">>> Aguardando: desbloqueie o celular (o teste segue sozinho)"
      [[ $(wakefulness) == *Awake* ]] || ad shell input keyevent KEYCODE_WAKEUP
    fi
    i=$((i + 1))
    if (( i > 60 )); then
      echo "!!! Tempo esgotado esperando o desbloqueio"
      return 1
    fi
    sleep 2
  done
}

run_case() {
  local name=$1 mode=$2 ui=$3 saw=$4 op20=$5 op21=$6 fsi=$7 t0 f
  echo
  echo "=================== Cenário $name: modo=$mode ui=$ui sobreposição=$saw 10020=$op20 10021=$op21 telaCheia=$fsi"
  wait_unlocked || return 1
  ad shell am force-stop $PKG
  ad shell appops set $PKG SYSTEM_ALERT_WINDOW "$saw"
  # "-" = aparelho sem as permissões próprias da Xiaomi (emulador, outras marcas)
  [[ $op20 == - ]] || ad shell appops set $PKG 10020 "$op20"
  [[ $op21 == - ]] || ad shell appops set $PKG 10021 "$op21"
  [[ $fsi == - ]] || ad shell appops set --uid $PKG USE_FULL_SCREEN_INTENT "$fsi"
  t0=$(dsh "date '+%m-%d %H:%M:%S.000'")
  ad shell am start -n $PKG/.MainActivity --es s7mode "$mode" --es s7ui "$ui" --ez s7reset true \
    --es s7args "--media=$MEDIA" > /dev/null
  sleep 7
  echo "1) app aberto: foco=$(focus)"
  ad shell input keyevent KEYCODE_HOME
  sleep 2
  echo "2) tela inicial: foco=$(focus)"
  ad shell input keyevent KEYCODE_SLEEP
  sleep 5
  echo "3) 5 s depois de apagar: $(wakefulness) | $(keyguard) | retomada: $(s7resumed)"
  ad shell input keyevent KEYCODE_WAKEUP
  sleep 3
  f=$(focus)
  echo "4) 3 s depois de acender: $(wakefulness) | $(keyguard) | foco=$f | retomada: $(s7resumed)"
  # No celular, só fotografa a tela do S7 (a do sistema pode ter notificações pessoais).
  # S7_SHOT_ALWAYS=1 (emulador, sem dados pessoais) fotografa sempre.
  if [[ $f == "$PKG"* || ${S7_SHOT_ALWAYS:-0} == 1 ]]; then
    sleep 2
    ad exec-out screencap -p > "$OUT/$name.png" && echo "   captura: $(cygpath -w "$OUT/$name.png")"
  fi
  sleep 2
  echo "5) memória do app: $(dsh dumpsys meminfo $PKG | grep -m1 -o 'TOTAL PSS: *[0-9]*') kB"
  echo "--- s7.log (segundos desde a 1ª linha)"
  dsh cat "$APPLOG" | sort -n -s -k1,1 \
    | awk 'NR==1{t0=$1} {printf "%7.3f %s\n", ($1-t0)/1000, substr($0, length($1)+2)}' | tee "$OUT/$name.log"
  # Só linhas do S7 sobre abertura de telas/bloqueio: outras linhas do sistema (ex.: AppsFilter)
  # citam outros apps instalados, que não interessam ao teste.
  echo "--- logcat (abertura de telas e bloqueio, só do S7)"
  dsh "logcat -d -v time -T '$t0'" | grep -F "$PKG" \
    | grep -E 'Background activity|BAL_|MIUILOG|Permission Denied|START u0|[Ff]ull ?[Ss]creen ?[Ii]ntent|FSI' \
    | grep -v -E 'AppsFilter|PowerRankHelperHolder|avc: |MiuiFullScreenTaskRepository|DynamicDDSService' \
    | cut -c1-260 | head -25 | tee "$OUT/$name.logcat"
}

while (( $# >= 7 )); do
  run_case "$1" "$2" "$3" "$4" "$5" "$6" "$7" || { echo "!!! Parando aqui"; break; }
  shift 7
done
