// SPDX-License-Identifier: GPL-3.0-or-later
package io.github.ericderre.soundmix

import android.app.Application
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * Cria o motor do Flutter junto com o processo e o guarda no cache. A tela
 * (MainActivity) só se liga a ele: o "Voltar" ou tirar o app dos recentes fecha
 * a tela, mas o motor — e a música — continuam enquanto a sessão de mídia toca.
 * Sem isso, o Flutter destrói o motor com a tela e o mpv para (ver o README do
 * mpv_audio_kit, "Background playback").
 */
class SoundMixApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        val engine = FlutterEngine(this)
        // O MediaStore não depende da tela: o canal fica no motor, uma vez só.
        MediaStoreChannel.register(engine, this)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
    }

    companion object {
        const val ENGINE_ID = "soundmix_main"
    }
}
