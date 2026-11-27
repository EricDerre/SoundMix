// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s7_lockscreen

import android.content.Context
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Tela de bloqueio em Flutter: usa a engine "lockMain" (pré-aquecida pelo LockController,
 * derivada da engine do player) e continua viva entre uma tela e outra.
 */
class FlutterLockActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setShowWhenLocked(true)
        setTurnScreenOn(false)
        LockController.onLockEvent(this, "onCreate")
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine = S7Engines.lock(context)

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "s7/lock").setMethodCallHandler { call, result ->
            when (call.method) {
                "unlock" -> {
                    LockController.unlock(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "s7/lock").setMethodCallHandler(null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        LockController.onLockEvent(this, "primeiroQuadro")
    }

    override fun onResume() {
        super.onResume()
        LockController.onLockEvent(this, "onResume")
    }

    override fun onPause() {
        LockController.onLockEvent(this, "onPause")
        super.onPause()
    }

    override fun onStop() {
        LockController.onLockEvent(this, "onStop")
        super.onStop()
    }

    override fun onDestroy() {
        LockController.onLockEvent(this, "onDestroy")
        super.onDestroy()
    }
}
