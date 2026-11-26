#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Gera os casos de teste do S4 (trechos WAV mono 16 kHz) e o manifesto cases.json.
# Uso: bash make_cases.sh <pasta s3-media> <pasta s4-media>
set -euo pipefail
S3="$1"; S4="$2"
TOOL="$(cd "$(dirname "$0")" && pwd)"
OUT="$S4/cases"; TMP="$S4/tmp"
mkdir -p "$OUT" "$TMP"

FADE="$S3/formats/fade.opus"; INV="$S3/formats/invincible.webm"
WELCOME="$S3/album/01.opus"; HEART="$S3/album/02.opus"
SPECTRE="$S4/src/spectre.opus"; CARTOON="$S4/src/TI9w3sLjrqo.opus"; TOBU="$S4/src/BmrSzhw3rGE.opus"
PHONE="highpass=f=300,lowpass=f=3400,volume=-20dB"
ECHO="aecho=0.8:0.6:60|130:0.35|0.25"

clip() { # id fonte inicio duracao [filtros]
  local f="${5:-anull}"
  ffmpeg -v error -y -ss "$3" -t "$4" -i "$2" -ac 1 -ar 16000 -af "$f" -c:a pcm_s16le "$OUT/$1.wav"
}
noisy() { # id fonte inicio duracao snr semente [filtros]
  ffmpeg -v error -y -ss "$3" -t "$4" -i "$2" -ac 1 -ar 16000 -af "${7:-anull}" -c:a pcm_s16le "$TMP/$1.wav"
  python -I "$TOOL/mix_noise.py" "$TMP/$1.wav" "$OUT/$1.wav" "$5" "$6" > /dev/null
}

clip  fade_limpo          "$FADE"    120 12
clip  fade_inicio         "$FADE"     20 12
noisy fade_ruido10        "$FADE"     90 12 10 1
noisy fade_ruido0         "$FADE"    150 12  0 2
noisy fade_telefone       "$FADE"    200 12 15 3 "$PHONE"
clip  fade_5s             "$FADE"     60  5
clip  fade_acelerado3pct  "$FADE"    100 12 "asetrate=16000*1.03,aresample=16000"
noisy invincible_eco      "$INV"     120 12 10 4 "$ECHO"
clip  welcome_limpo       "$WELCOME"  40 12
noisy heart_ruido5        "$HEART"    60 12  5 5
noisy spectre_telefone    "$SPECTRE"  80 12 15 6 "$PHONE"
noisy cartoon_ruido10     "$CARTOON"  60 12 10 7
noisy tobu_telefone       "$TOBU"     90 12 15 8 "$PHONE"
python -I "$TOOL/mix_noise.py" --so-ruido "$OUT/negativo_ruido.wav" 12 9
ffmpeg -v error -y -f lavfi -i "sine=frequency=440:sample_rate=16000:duration=12" -af "volume=0.5" -c:a pcm_s16le "$OUT/negativo_seno.wav"

python -I - "$OUT" > "$S4/cases.json" <<'PY'
import json, os, sys
d = sys.argv[1]
expect = {
  'fade': ('Fade', 'Alan Walker'), 'invincible': ('Invincible', None), 'welcome': ('Welcome to Walkerworld', 'Alan Walker'),
  'heart': ('Heart over Mind', 'Alan Walker'), 'spectre': ('Spectre 2.0', 'Alan Walker'),
  'cartoon': ('On & On', 'Cartoon'), 'tobu': ('Hope', 'Tobu'), 'negativo': (None, None),
}
cases = []
for f in sorted(os.listdir(d)):
    if f.endswith('.wav'):
        key = f.split('_')[0]
        t, a = expect[key]
        cases.append({'id': f[:-4], 'file': os.path.join(d, f), 'expectTitle': t, 'expectArtist': a})
print(json.dumps(cases, indent=2, ensure_ascii=False))
PY
echo "casos gerados: $(ls "$OUT" | wc -l)"
