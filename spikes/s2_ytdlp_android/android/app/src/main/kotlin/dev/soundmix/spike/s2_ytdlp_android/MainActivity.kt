// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s2_ytdlp_android

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity

/**
 * Spike S2: yt-dlp rodando no próprio celular via youtubedl-android
 * (Python 3.12 + yt-dlp + QuickJS + FFmpeg embutidos).
 *
 * Disparo pelo adb:
 *   am start -n <pacote>/.MainActivity --es s2args "--singles=id1,id2 --batch=id3,id4 --playlist=URL"
 * Resultado: Android/data/<pacote>/files/out/result_s2.json (+ s2.log)
 */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        val files = getExternalFilesDir(null)!! // cria a pasta com o dono certo
        super.onCreate(savedInstanceState)
        val args = intent?.getStringExtra("s2args") ?: return
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        Thread { Spike(applicationContext, files, args).run() }.start()
    }
}
