# 05 — Aba Studio (ferramentas para músicos)

## Funções planejadas

- **Análise:** BPM com grade de batidas e compassos, tonalidade (ex.: F#m), afinação de referência (ex.: A = 432/440/442 Hz), forma de onda.
- **Prática:** pitch em semitons e cents sem mudar o tempo; tempo de 0,5× a 1,5× sem mudar o tom; loop A-B; metrônomo alinhado à grade; afinador pelo microfone.
- **Stems:** separar vocal, bateria, baixo e outros (4) ou também guitarra e piano (6); mixer com mudo/solo/volume por faixa; exportar stems e trechos.
- **Extra:** transcrever notas para MIDI (ex.: a linha de baixo).

## Componentes escolhidos

| Função | Escolha | Licença | Observações |
|---|---|---|---|
| Batidas, BPM, compasso | **Beat This!** (JKU, exportado para ONNX) | MIT | Estado da arte; o BPM sai dos tempos das batidas. A extração de features precisa ser idêntica à original (22,05 kHz, mono por média, STFT 1024/441, mel, `log1p(1000·x)`), em janelas de 30 s |
| Tonalidade | Algoritmo próprio (croma + perfis de tonalidade) | nosso | Fica melhor sobre stems sem bateria; alternativa: libKeyFinder (GPL-3.0) |
| Afinação de referência | Algoritmo próprio (desvio dos picos espectrais) | nosso | Simples |
| Pitch e tempo em tempo real | **Signalsmith Stretch** (C++11, só cabeçalhos) | MIT | Feito para tempo real e renderização offline; alternativas: Rubber Band (GPL) e `scaletempo2` do mpv |
| Mixer de stems | **flutter_soloud** | MIT | Vozes sincronizadas com precisão de amostra, barramentos, EQ, FFT |
| Separação | **HTDemucs** (4 stems) / **htdemucs_6s** (6 stems) em ONNX | MIT (código e pesos originais) | 258–304 MB em fp32; versão de 136 MB com pesos fp16 |
| Notas → MIDI | Basic Pitch (Spotify), ONNX/TFLite | Apache-2.0 | Leve |
| ~~Essentia~~ | Evitar | AGPL-3.0; modelos CC BY-NC-ND | Pesada para compilar no Android |

Cuidado com exportações no Hugging Face: algumas estão marcadas CC BY-NC. Usar só as MIT.

## Desempenho real da separação (números publicados)

| Onde | Resultado |
|---|---|
| Galaxy S23 Ultra, GPU (LiteRT OpenCL) | 60 s de música em ~21 s (RTF 0,35) → música de 4 min ≈ 1,5 min; pico de ~1,9 GB de RAM |
| CPU Apple M4 Pro (ONNX Runtime) | RTF ~0,20 (≈ 50 s para 4 min), ~1,1 GB de RAM |
| ONNX Runtime no Android com configurações padrão | Um projeto mediu pico de **5 GB** até ajustar a arena e o padrão de memória |
| GPU no PC (CUDA/DirectML) | "≥ 5× mais rápido que CPU", segundo o autor do modelo → estimativa de 15–40 s na GTX 1650 (medir) |

Num celular intermediário rodando em CPU, a expectativa é de vários minutos e risco de faltar memória — **medir no seu aparelho**.

**Estratégia:** separar **no PC por padrão** (o celular envia a música e recebe os stems pela rede local). No celular, um "modo lento" opcional, se o aparelho aguentar. Os modelos são baixados sob demanda do Hugging Face, fora do APK.

## Integração ONNX no Flutter (decidir no spike S5)

`onnxruntime_v2` (DirectML no Windows, NNAPI no Android), `onnxruntime` (FFI, CPU, 5 plataformas), `flutter_onnxruntime` (CPU), `ort` (Rust; DirectML/XNNPACK). No Android, a exportação LiteRT do HTDemucs (soniqo) roda na GPU.

## Spike S5 (antes da Fase 4)

- HTDemucs no PC (GTX 1650) e no seu celular: tempo e memória para uma música de 4 min.
- `flutter_soloud` tocando 4–6 stems sincronizados com Signalsmith Stretch ao vivo (qualidade em ±2 semitons e a 0,75×).

## Fontes

- [soniqo/HTDemucs-Android](https://huggingface.co/soniqo/HTDemucs-Android) · [StemSplitio/htdemucs-6s-onnx](https://huggingface.co/StemSplitio/htdemucs-6s-onnx) · [StemSplitio/htdemucs-onnx](https://huggingface.co/StemSplitio/htdemucs-onnx)
- [Beat This! (ONNX)](https://huggingface.co/musetric/beat-this-onnx) · [artigo do Beat This!](https://arxiv.org/abs/2407.21658)
- [Signalsmith Stretch](https://github.com/Signalsmith-Audio/signalsmith-stretch) · [Basic Pitch](https://github.com/spotify/basic-pitch)
- [Licenças da Essentia](https://essentia.upf.edu/licensing_information.html)
- Memória do ONNX Runtime no Android: [edytlab #861](https://github.com/laadtushar/edytlab/pull/861) · [mixar #692](https://github.com/geovannimp/mixar/pull/692)
- Pacotes ONNX: [onnxruntime](https://pub.dev/packages/onnxruntime) · [onnxruntime_v2](https://pub.dev/documentation/onnxruntime_v2/latest) · [flutter_onnxruntime](https://pub.dev/packages/flutter_onnxruntime)
