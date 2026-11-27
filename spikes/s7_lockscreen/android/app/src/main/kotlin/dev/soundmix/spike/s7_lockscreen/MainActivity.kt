// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s7_lockscreen

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Tela principal do spike: a engine do player sai do grupo "s7_group", de onde a engine
 * da tela de bloqueio também é derivada. Parâmetros do teste chegam por extras:
 *   am start -n <pacote>/.MainActivity --es s7mode overlay|overlay_on|fsi|fsi_on|none
 *     --es s7ui native|flutter --ez s7reset true --es s7args "--media=<arquivo>"
 */
class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Cria Android/data/<pacote>/files pelo próprio app (pastas do adb ficam inacessíveis).
        getExternalFilesDir(null)
        S7Log.file(this)
        if (intent?.getBooleanExtra("s7reset", false) == true) S7Log.reset(this)
        S7Engines.group(this) // antes do super: o FlutterActivity cria a engine a partir do grupo
        super.onCreate(savedInstanceState)
        LockController.enable(
            this,
            intent?.getStringExtra("s7mode") ?: "none",
            intent?.getStringExtra("s7ui") ?: "native",
        )
    }

    override fun getCachedEngineGroupId(): String? = S7Engines.GROUP

    // O Flutter ignora "dart_entrypoint_args" vindos de fora do app: os argumentos chegam pelo extra.
    override fun getDartEntrypointArgs(): List<String> =
        (intent?.getStringExtra("s7args")?.split(" ")?.filter { it.isNotBlank() } ?: emptyList()) +
            "--log=${S7Log.file(this).absolutePath}"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "s7/main").setMethodCallHandler { call, result ->
            when (call.method) {
                "showLock" -> {
                    LockController.launch("botão")
                    result.success(null)
                }
                "status" -> result.success("modo=${LockController.mode} ui=${LockController.ui}\n${LockController.status()}")
                else -> result.notImplemented()
            }
        }
    }
}
