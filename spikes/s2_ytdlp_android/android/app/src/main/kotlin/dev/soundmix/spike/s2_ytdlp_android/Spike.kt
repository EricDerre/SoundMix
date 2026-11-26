// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s2_ytdlp_android

import android.content.Context
import com.yausername.ffmpeg.FFmpeg
import com.yausername.youtubedl_android.YoutubeDL
import com.yausername.youtubedl_android.YoutubeDLRequest
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/** Bateria do spike S2. Mede tempos, sucesso e o uso do QuickJS. */
class Spike(private val ctx: Context, private val files: File, args: String) {
    private val opts: Map<String, String> = args.split(" ")
        .filter { it.startsWith("--") && it.contains("=") }
        .associate { it.substring(2, it.indexOf('=')) to it.substring(it.indexOf('=') + 1) }
    private val out = File(files, "out").apply { mkdirs() }
    private val downloads = File(files, "downloads").apply { mkdirs() }
    private val cache = File(files, "ytdlp-cache")
    private val archive = File(files, "archive.txt")
    private val logFile = File(out, "s2.log")
    private val result = JSONObject()

    private fun log(msg: String) = logFile.appendText("${System.currentTimeMillis()} $msg\n")
    private fun now() = System.currentTimeMillis()
    private fun list(k: String) = opts[k]?.split(",")?.filter { it.isNotBlank() } ?: emptyList()
    private fun url(id: String) = "https://music.youtube.com/watch?v=$id"

    fun run() {
        try {
            log("inicio")
            var t = now()
            YoutubeDL.getInstance().init(ctx)
            FFmpeg.getInstance().init(ctx)
            result.put("initMs", now() - t)
            result.put("versionBefore", YoutubeDL.getInstance().version(ctx))
            t = now()
            result.put(
                "update",
                try {
                    YoutubeDL.getInstance().updateYoutubeDL(ctx, YoutubeDL.UpdateChannel.STABLE)?.name
                } catch (e: Exception) {
                    "erro: ${e.message}"
                }
            )
            result.put("updateMs", now() - t)
            result.put("versionAfter", YoutubeDL.getInstance().version(ctx))
            log("init ${result.opt("initMs")} ms; yt-dlp ${result.opt("versionAfter")}")

            val singles = list("singles")
            val batch = list("batch")
            val playlist = opts["playlist"]

            // Fase B: só extração (--simulate) de 3 faixas, sem cache e com cache
            val ext = JSONArray()
            for (useCache in listOf(false, true)) {
                for (id in singles.take(3)) {
                    val req = YoutubeDLRequest(url(id))
                        .addOption("--simulate")
                        .addOption("-v")
                        .addOption("-f", "bestaudio[acodec=opus]/bestaudio")
                    if (useCache) req.addOption("--cache-dir", cache.absolutePath)
                    ext.put(exec(req, if (useCache) "extracao_cache" else "extracao", id))
                }
            }
            result.put("extracao", ext)

            // Fase C: download individual (uma chamada por faixa)
            val ind = JSONArray()
            for (id in singles.take(5)) ind.put(exec(download(YoutubeDLRequest(url(id))), "download", id))
            result.put("downloadIndividual", ind)

            // Fase D: álbum inteiro numa única chamada
            if (playlist != null) {
                result.put("downloadAlbum", exec(download(YoutubeDLRequest(playlist)), "album", "playlist"))
            }

            // Fase E: lote de URLs numa única chamada
            if (batch.isNotEmpty()) {
                result.put(
                    "downloadLote",
                    exec(download(YoutubeDLRequest(batch.map(::url))), "lote", "${batch.size} urls")
                )
            }

            val inv = JSONArray()
            downloads.walkTopDown().filter { it.isFile }.forEach {
                inv.put(JSONObject().put("path", it.relativeTo(downloads).path).put("kb", it.length() / 1024))
            }
            result.put("arquivos", inv)
        } catch (e: Throwable) {
            result.put("fatal", e.toString())
            result.put("causa", (e.cause ?: e).toString())
            log("FATAL ${e.stackTraceToString()}")
        }
        val tmp = File(out, "result_s2.tmp")
        tmp.writeText(result.toString(2))
        tmp.renameTo(File(out, "result_s2.json"))
        log("fim")
    }

    /** Mesma configuração validada no S1 (yt-dlp-soundmix.conf). */
    private fun download(req: YoutubeDLRequest): YoutubeDLRequest = req
        .addOption("-f", "bestaudio[acodec=opus]/bestaudio")
        .addOption("-x")
        .addOption("--audio-format", "opus")
        .addOption("--audio-quality", "0")
        .addOption("--embed-metadata")
        .addOption("--embed-thumbnail")
        .addOption("--convert-thumbnails", "jpg")
        .addOption(
            "--ppa",
            "ThumbnailsConvertor+ffmpeg_o:-c:v mjpeg -qmin 1 -qscale:v 1 -vf crop=\"'if(gt(ih,iw),iw,ih)':'if(gt(iw,ih),ih,iw)'\""
        )
        .addOption("--parse-metadata", "%(release_year)s:%(meta_date)s")
        .addOption("--parse-metadata", "%(playlist_index|)s:%(meta_track)s")
        .addOption("--parse-metadata", "%(artists.0,artist)s:%(meta_album_artist)s")
        .addOption("--parse-metadata", ":(?P<meta_description>)")
        .addOption("--parse-metadata", ":(?P<meta_synopsis>)")
        .addOption("--parse-metadata", ":(?P<meta_comment>)")
        .addOption("--parse-metadata", ":(?P<meta_purl>)")
        .addOption("--parse-metadata", ":(?P<meta_genre>)")
        .addOption("--sleep-requests", "1")
        .addOption("--no-mtime")
        .addOption("--cache-dir", cache.absolutePath)
        .addOption("--download-archive", archive.absolutePath)
        .addOption("-o", downloads.absolutePath + "/%(artists.0,artist)s/%(album)s/%(playlist_index&{:02d} |)s%(track)s.%(ext)s")
        .addOption("--print", "after_move:OK|%(id)s|%(filepath)s")

    private fun exec(req: YoutubeDLRequest, phase: String, label: String): JSONObject {
        val r = JSONObject().put("fase", phase).put("item", label)
        val t = now()
        try {
            val resp = YoutubeDL.getInstance().execute(req, null, null)
            r.put("ok", true).put("exit", resp.exitCode)
            r.put("baixados", resp.out.lines().count { it.startsWith("OK|") })
            r.put("jsc", resp.err.lines().firstOrNull { it.contains("[jsc") }?.trim())
            r.put("runtimes", resp.err.lines().firstOrNull { it.contains("JS runtimes") }?.trim())
            r.put("avisos", JSONArray(resp.err.lines().filter { it.startsWith("WARNING") }.take(5)))
        } catch (e: Exception) {
            val msg = (e.message ?: e.toString()).lines().filter { it.isNotBlank() }
            r.put("ok", false).put("erro", msg.takeLast(4).joinToString(" | "))
        }
        r.put("ms", now() - t)
        log("$phase $label -> $r")
        return r
    }
}
