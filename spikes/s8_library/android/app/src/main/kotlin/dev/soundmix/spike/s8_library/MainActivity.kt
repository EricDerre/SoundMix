// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s8_library

import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Cria Android/data/<pacote>/files pelo próprio sistema (pastas criadas
        // pelo adb pertencem ao "shell" e o app não acessa).
        getExternalFilesDir(null)
        super.onCreate(savedInstanceState)
    }

    // Só para o spike: o Flutter ignora "dart_entrypoint_args" vindos de fora do app.
    // am start -n <pacote>/.MainActivity --es s8args "--mode=all"
    override fun getDartEntrypointArgs(): List<String>? =
        intent?.getStringExtra("s8args")?.split(" ")?.filter { it.isNotBlank() }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "s8/mediastore")
            .setMethodCallHandler { call, result ->
                if (call.method != "list") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                Thread {
                    try {
                        val rows = queryAudio()
                        runOnUiThread { result.success(rows) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("mediastore", e.toString(), null) }
                    }
                }.start()
            }
    }

    /// Todas as músicas que o MediaStore conhece, em colunas (listas paralelas),
    /// que atravessam o canal bem mais rápido que uma lista de mapas.
    private fun queryAudio(): Map<String, Any> {
        val t0 = SystemClock.elapsedRealtimeNanos()
        val uri = if (Build.VERSION.SDK_INT >= 29) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }
        val projection = arrayOf(
            MediaStore.Audio.Media._ID,
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_MODIFIED,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.MIME_TYPE,
        )
        val ids = ArrayList<Long>()
        val paths = ArrayList<String>()
        val sizes = ArrayList<Long>()
        val modified = ArrayList<Long>()
        val durations = ArrayList<Long>()
        val mimes = ArrayList<String?>()
        contentResolver.query(uri, projection, null, null, null)?.use { c ->
            val iId = c.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            val iData = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DATA)
            val iSize = c.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
            val iMod = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_MODIFIED)
            val iDur = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
            val iMime = c.getColumnIndexOrThrow(MediaStore.Audio.Media.MIME_TYPE)
            while (c.moveToNext()) {
                ids.add(c.getLong(iId))
                paths.add(c.getString(iData) ?: "")
                sizes.add(c.getLong(iSize))
                modified.add(c.getLong(iMod) * 1000)
                durations.add(c.getLong(iDur))
                mimes.add(c.getString(iMime))
            }
        }
        return mapOf(
            "id" to ids.toLongArray(),
            "path" to paths,
            "size" to sizes.toLongArray(),
            "modifiedMs" to modified.toLongArray(),
            "durationMs" to durations.toLongArray(),
            "mime" to mimes,
            "queryMs" to (SystemClock.elapsedRealtimeNanos() - t0) / 1_000_000.0,
        )
    }
}
