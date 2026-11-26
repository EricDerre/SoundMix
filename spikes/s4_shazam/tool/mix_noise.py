# SPDX-License-Identifier: GPL-3.0-or-later
"""Mistura ruído rosa num WAV PCM 16 bits mono com relação sinal/ruído exata.

Uso: python -I mix_noise.py ENTRADA.wav SAIDA.wav SNR_DB SEMENTE
     python -I mix_noise.py --so-ruido SAIDA.wav SEGUNDOS SEMENTE   (só ruído, -20 dBFS)
Somente biblioteca padrão (sem numpy).
"""
import array
import math
import random
import sys
import wave

RATE = 16000


def pink(n, rng):
    # Filtro de Paul Kellet sobre ruído branco gaussiano
    b0 = b1 = b2 = b3 = b4 = b5 = b6 = 0.0
    out = [0.0] * n
    for i in range(n):
        w = rng.gauss(0.0, 1.0)
        b0 = 0.99886 * b0 + w * 0.0555179
        b1 = 0.99332 * b1 + w * 0.0750759
        b2 = 0.96900 * b2 + w * 0.1538520
        b3 = 0.86650 * b3 + w * 0.3104856
        b4 = 0.55000 * b4 + w * 0.5329522
        b5 = -0.7616 * b5 - w * 0.0168980
        out[i] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362
        b6 = w * 0.115926
    return out


def rms(xs):
    return math.sqrt(sum(x * x for x in xs) / max(1, len(xs)))


def write(path, samples):
    data = array.array('h', (max(-32768, min(32767, int(round(s)))) for s in samples))
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(data.tobytes())


def main():
    if sys.argv[1] == '--so-ruido':
        out, seconds, seed = sys.argv[2], float(sys.argv[3]), int(sys.argv[4])
        n = int(seconds * RATE)
        p = pink(n, random.Random(seed))
        k = (32768 * 10 ** (-20 / 20)) / rms(p)
        write(out, (x * k for x in p))
        return
    src, out, snr_db, seed = sys.argv[1], sys.argv[2], float(sys.argv[3]), int(sys.argv[4])
    with wave.open(src, 'rb') as w:
        assert w.getnchannels() == 1 and w.getsampwidth() == 2 and w.getframerate() == RATE, src
        sig = array.array('h', w.readframes(w.getnframes()))
    s = [float(x) for x in sig]
    p = pink(len(s), random.Random(seed))
    k = (rms(s) / 10 ** (snr_db / 20)) / rms(p)
    write(out, (a + b * k for a, b in zip(s, p)))
    print(f'{out}: SNR alvo {snr_db} dB, RMS sinal {rms(s):.0f}, RMS ruido {rms(p) * k:.0f}')


if __name__ == '__main__':
    main()
