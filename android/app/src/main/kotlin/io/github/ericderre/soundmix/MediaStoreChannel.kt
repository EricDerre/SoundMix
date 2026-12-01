// SPDX-License-Identifier: GPL-3.0-or-later
package io.github.ericderre.soundmix

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Lista as músicas que o MediaStore conhece (validado no spike S8, ADR 0006).
 * Devolve colunas em listas paralelas, que atravessam o canal bem mais rápido
 * que uma lista de mapas. A consulta roda fora da thread principal.
 */
object MediaStoreChannel {
    fun register(engine: FlutterEngine, context: Context) {
        val app = context.applicationContext
        val main = Handler(Looper.getMainLooper())
        MethodChannel(engine.dartExecutor.binaryMessenger, "soundmix/mediastore").setMethodCallHandler { call, result ->
            if (call.method != "list") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            Thread {
                try {
                    val rows = queryAudio(app)
                    main.post { result.success(rows) }
                } catch (e: Exception) {
                    main.post { result.error("mediastore", e.toString(), null) }
                }
            }.start()
        }
    }

    private fun queryAudio(context: Context): Map<String, Any> {
        val uri = if (Build.VERSION.SDK_INT >= 29) {
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        } else {
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        }
        val projection = arrayOf(
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.SIZE,
            MediaStore.Audio.Media.DATE_MODIFIED,
            MediaStore.Audio.Media.DURATION,
            MediaStore.Audio.Media.TITLE,
            MediaStore.Audio.Media.ARTIST,
            MediaStore.Audio.Media.ALBUM,
        )
        val paths = ArrayList<String>()
        val sizes = ArrayList<Long>()
        val modified = ArrayList<Long>()
        val durations = ArrayList<Long>()
        val titles = ArrayList<String?>()
        val artists = ArrayList<String?>()
        val albums = ArrayList<String?>()
        // Só músicas: deixa de fora toques, notificações e alarmes.
        val selection = "${MediaStore.Audio.Media.IS_MUSIC} != 0"
        context.contentResolver.query(uri, projection, selection, null, null)?.use { c ->
            val iData = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DATA)
            val iSize = c.getColumnIndexOrThrow(MediaStore.Audio.Media.SIZE)
            val iMod = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DATE_MODIFIED)
            val iDur = c.getColumnIndexOrThrow(MediaStore.Audio.Media.DURATION)
            val iTitle = c.getColumnIndexOrThrow(MediaStore.Audio.Media.TITLE)
            val iArtist = c.getColumnIndexOrThrow(MediaStore.Audio.Media.ARTIST)
            val iAlbum = c.getColumnIndexOrThrow(MediaStore.Audio.Media.ALBUM)
            while (c.moveToNext()) {
                paths.add(c.getString(iData) ?: "")
                sizes.add(c.getLong(iSize))
                modified.add(c.getLong(iMod) * 1000)
                durations.add(c.getLong(iDur))
                titles.add(c.getString(iTitle))
                artists.add(c.getString(iArtist))
                albums.add(c.getString(iAlbum))
            }
        }
        return mapOf(
            "path" to paths,
            "size" to sizes.toLongArray(),
            "modifiedMs" to modified.toLongArray(),
            "durationMs" to durations.toLongArray(),
            "title" to titles,
            "artist" to artists,
            "album" to albums,
        )
    }
}
