// SPDX-License-Identifier: GPL-3.0-or-later
package io.github.ericderre.soundmix

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * A tela usa o motor que a SoundMixApplication criou e não o destrói ao fechar.
 * Também pede a permissão de ler as músicas (o pedido precisa de uma tela).
 */
class MainActivity : FlutterActivity() {
    private var permissions: MethodChannel? = null
    private var pending: MethodChannel.Result? = null

    override fun getCachedEngineId(): String = SoundMixApplication.ENGINE_ID

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        permissions = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "soundmix/permissions").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasAudio" -> result.success(hasAudio())
                    "requestAudio" -> requestAudio(result)
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        // O motor continua vivo sem esta tela: solta o canal que aponta para ela.
        permissions?.setMethodCallHandler(null)
        permissions = null
        pending?.success(hasAudio())
        pending = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private val audioPermission =
        if (Build.VERSION.SDK_INT >= 33) Manifest.permission.READ_MEDIA_AUDIO else Manifest.permission.READ_EXTERNAL_STORAGE

    private fun hasAudio() = checkSelfPermission(audioPermission) == PackageManager.PERMISSION_GRANTED

    private fun requestAudio(result: MethodChannel.Result) {
        if (hasAudio()) {
            result.success(true)
            return
        }
        pending?.success(false)
        pending = result
        requestPermissions(arrayOf(audioPermission), REQUEST_AUDIO)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_AUDIO) return
        pending?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        pending = null
    }

    private companion object {
        const val REQUEST_AUDIO = 7001
    }
}
