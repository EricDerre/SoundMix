# SPDX-License-Identifier: GPL-3.0-or-later
# Lista as sessões dos controles de mídia do Windows (SMTC) cujo título ou
# app combine com o filtro. Só mostra as sessões do teste, nunca as outras.
param([string]$Filtro = 'SoundMix|s3_')

Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and
        $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
function Wait-WinRt($op, [Type]$type) {
    $task = $asTaskGeneric.MakeGenericMethod($type).Invoke($null, @($op))
    $null = $task.Wait(5000)
    $task.Result
}

$null = [Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime]
$mgr = Wait-WinRt ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
$found = 0
foreach ($s in $mgr.GetSessions()) {
    $p = Wait-WinRt ($s.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
    if ("$($p.Title) $($s.SourceAppUserModelId)" -match $Filtro) {
        $found++
        'app: {0} | titulo: {1} | artista: {2} | album: {3} | estado: {4}' -f $s.SourceAppUserModelId, $p.Title, $p.Artist, $p.AlbumTitle, $s.GetPlaybackInfo().PlaybackStatus
    }
}
"sessoes SMTC do teste encontradas: $found"
