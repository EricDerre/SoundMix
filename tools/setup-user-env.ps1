# SPDX-License-Identifier: GPL-3.0-or-later
# Configura as ferramentas do SoundMix no SEU Windows (fora do app Claude).
#
# Por que: o app Claude roda isolado (MSIX). O que ele grava em variáveis de
# ambiente e no AppData fica numa área privada dele, invisível para o seu
# terminal, o Explorer e o Android Studio. Este script faz a configuração
# "de verdade" para o seu usuário. Não precisa de administrador.
#
# Rode UMA vez num PowerShell normal (Win+X > Terminal), fora do Claude:
#   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Documents\SoundMix\tools\setup-user-env.ps1"
# Depois feche e abra o terminal de novo.

$dev = Join-Path $env:USERPROFILE 'develop'
$sdk = Join-Path $dev 'android-sdk'
$jbr = Join-Path $env:LOCALAPPDATA 'Programs\Android Studio\jbr'

[Environment]::SetEnvironmentVariable('ANDROID_HOME', $sdk, 'User')
[Environment]::SetEnvironmentVariable('PUB_CACHE', (Join-Path $dev 'pub-cache'), 'User')

$add = @(
    (Join-Path $dev 'flutter\bin'),
    (Join-Path $sdk 'platform-tools'),
    (Join-Path $sdk 'emulator'),
    (Join-Path $dev 'tools\yt-dlp'),
    (Join-Path $dev 'tools\gh\bin')
)
$atual = @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';' | Where-Object { $_ })
$novo = @($add | Where-Object { $atual -notcontains $_ }) + $atual
[Environment]::SetEnvironmentVariable('Path', ($novo -join ';'), 'User')

$flutter = Join-Path $dev 'flutter\bin\flutter.bat'
& $flutter config --android-sdk $sdk --jdk-dir $jbr --android-studio-dir (Split-Path $jbr)
# Desliga o envio de estatísticas de uso do Flutter/Dart (opcional; remova se quiser manter).
& $flutter --disable-analytics

Write-Host ''
Write-Host 'Pronto. Feche e abra o terminal; depois rode: flutter doctor'
Write-Host "Android Studio: $(Split-Path $jbr)\bin\studio64.exe (pode fixar no Iniciar)"
