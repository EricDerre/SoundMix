# SPDX-License-Identifier: GPL-3.0-or-later
# Ambiente de desenvolvimento do SoundMix para a sessão atual do PowerShell.
# Uso (com o ponto na frente, para valer na sessão atual):
#   . .\tools\dev-env.ps1
#
# Por que existe: o app Claude roda isolado (MSIX) e as variáveis de ambiente
# gravadas de dentro dele não valem fora (nem para novos processos dele).
# Por isso cada comando de build carrega este arquivo.

$dev = Join-Path $env:USERPROFILE 'develop'

$env:ANDROID_HOME = Join-Path $dev 'android-sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:JAVA_HOME = Join-Path $env:LOCALAPPDATA 'Programs\Android Studio\jbr'
$env:PUB_CACHE = Join-Path $dev 'pub-cache'

# Dentro do app Claude, o Java não consegue criar o socket local (AF_UNIX) na pasta
# temporária virtualizada e o Gradle falha com "Unable to establish loopback connection".
# Apontar esses sockets para uma pasta real resolve. (Fora do Claude não é necessário.)
$tmp = Join-Path $dev 'tmp'
New-Item -ItemType Directory -Force $tmp | Out-Null
$env:JAVA_TOOL_OPTIONS = "-Djdk.net.unixdomain.tmpdir=$tmp"

$add = @(
    (Join-Path $dev 'flutter\bin'),
    (Join-Path $env:ANDROID_HOME 'platform-tools'),
    (Join-Path $env:ANDROID_HOME 'emulator'),
    (Join-Path $env:ANDROID_HOME 'cmdline-tools\latest\bin'),
    (Join-Path $dev 'tools\yt-dlp'),
    (Join-Path $dev 'tools\gh\bin')
)
$env:Path = (($add + ($env:Path -split ';')) | Where-Object { $_ } | Select-Object -Unique) -join ';'
