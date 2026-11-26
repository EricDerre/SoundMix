// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s3_mpv_audio_kit

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Cria Android/data/<pacote>/files pelo próprio sistema (dono e permissões
        // corretos). Pastas criadas pelo adb pertencem ao "shell" e o app não acessa.
        getExternalFilesDir(null)
        super.onCreate(savedInstanceState)
    }

    // Só para o spike: o Flutter ignora "dart_entrypoint_args" vindos de fora do app
    // (IntentUtils.isIntentSelfSent). Aqui os argumentos do teste chegam pelo extra
    // "s3args": am start -n <pacote>/.MainActivity --es s3args "--mode=all --out=..."
    override fun getDartEntrypointArgs(): List<String>? =
        intent?.getStringExtra("s3args")?.split(" ")?.filter { it.isNotBlank() }
}
