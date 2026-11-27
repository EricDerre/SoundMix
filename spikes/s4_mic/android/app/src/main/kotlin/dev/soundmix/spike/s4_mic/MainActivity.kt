// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s4_mic

import android.Manifest
import android.annotation.SuppressLint
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.MediaPlayer
import android.media.MediaRecorder
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * Spike S4 com microfone real. O Kotlin só grava (AudioRecord, 16 kHz mono) e toca
 * (MediaPlayer); a assinatura e a consulta ao Shazam ficam no Dart (pacote s4_shazam).
 * Testes pelo adb: am start -n <pacote>/.MainActivity --es s4args '--mode=record --id=x ...'
 */
class MainActivity : FlutterActivity() {
    private val main = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Cria Android/data/<pacote>/files pelo próprio app (pastas do adb ficam inacessíveis).
        File(getExternalFilesDir(null), "out").mkdirs()
        super.onCreate(savedInstanceState)
        // Na interface (sem parâmetros de teste), pede o microfone; nos testes o adb já concedeu.
        if (intent?.getStringExtra("s4args") == null &&
            checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 1)
        }
    }

    // O Flutter ignora "dart_entrypoint_args" vindos de fora do app: os argumentos chegam pelo extra.
    override fun getDartEntrypointArgs(): List<String> =
        (intent?.getStringExtra("s4args")?.split(" ")?.filter { it.isNotBlank() } ?: emptyList()) +
            "--out=${File(getExternalFilesDir(null), "out").absolutePath}"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "s4/audio").setMethodCallHandler { call, result ->
            when (call.method) {
                "record" -> {
                    val seconds = call.argument<Int>("seconds") ?: 12
                    val source = call.argument<String>("source") ?: "voice"
                    Thread {
                        try {
                            val r = record(seconds, source)
                            main.post { result.success(r) }
                        } catch (e: Exception) {
                            main.post { result.error("record", e.toString(), null) }
                        }
                    }.start()
                }
                "play" -> play(
                    call.argument<String>("path") ?: "",
                    call.argument<Int>("offsetMs") ?: 0,
                    call.argument<Int>("seconds") ?: 15,
                    result,
                )
                else -> result.notImplemented()
            }
        }
    }

    /** Grava [seconds] segundos em PCM 16 bits, mono, 16 kHz (o formato que a assinatura usa). */
    @SuppressLint("MissingPermission") // concedida pelo adb ou pedida no onCreate
    private fun record(seconds: Int, source: String): Map<String, Any?> {
        val rate = 16000
        val src = when (source) {
            "mic" -> MediaRecorder.AudioSource.MIC
            "unprocessed" -> MediaRecorder.AudioSource.UNPROCESSED
            "camcorder" -> MediaRecorder.AudioSource.CAMCORDER
            else -> MediaRecorder.AudioSource.VOICE_RECOGNITION
        }
        val minBuf = AudioRecord.getMinBufferSize(rate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
        val rec = AudioRecord(src, rate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, maxOf(minBuf, rate))
        check(rec.state == AudioRecord.STATE_INITIALIZED) { "AudioRecord não inicializou (fonte $source)" }
        val total = rate * seconds
        val pcm = ShortArray(total)
        val t0 = SystemClock.elapsedRealtime()
        rec.startRecording()
        var n = 0
        try {
            while (n < total) {
                val r = rec.read(pcm, n, minOf(1600, total - n))
                check(r >= 0) { "AudioRecord.read devolveu $r" }
                n += r
            }
        } finally {
            rec.stop()
            rec.release()
        }
        val bytes = ByteBuffer.allocate(total * 2).order(ByteOrder.LITTLE_ENDIAN)
        bytes.asShortBuffer().put(pcm)
        val am = getSystemService(AudioManager::class.java)
        return mapOf(
            "pcm" to bytes.array(),
            "rate" to rate,
            "ms" to (SystemClock.elapsedRealtime() - t0).toInt(),
            "unprocessedSupported" to am.getProperty(AudioManager.PROPERTY_SUPPORT_AUDIO_SOURCE_UNPROCESSED),
        )
    }

    /** Toca [path] a partir de [offsetMs] pelo alto-falante e para depois de [seconds] segundos. */
    private fun play(path: String, offsetMs: Int, seconds: Int, result: MethodChannel.Result) {
        player?.release()
        var answered = false
        val mp = MediaPlayer()
        player = mp
        mp.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                .build()
        )
        mp.setOnPreparedListener {
            if (Build.VERSION.SDK_INT >= 26) it.seekTo(offsetMs.toLong(), MediaPlayer.SEEK_CLOSEST) else it.seekTo(offsetMs)
            it.start()
            if (!answered) {
                answered = true
                result.success(true)
            }
        }
        mp.setOnErrorListener { _, what, extra ->
            if (!answered) {
                answered = true
                result.error("play", "MediaPlayer erro $what/$extra", null)
            }
            true
        }
        try {
            mp.setDataSource(path)
            mp.prepareAsync()
        } catch (e: Exception) {
            answered = true
            result.error("play", e.toString(), null)
            return
        }
        main.postDelayed({
            if (player === mp) {
                mp.release()
                player = null
            }
        }, seconds * 1000L)
    }
}
