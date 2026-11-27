// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s7_lockscreen

import android.app.Activity
import android.app.AppOpsManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.FlutterEngineGroup
import io.flutter.embedding.engine.FlutterEngineGroupCache
import io.flutter.embedding.engine.dart.DartExecutor
import java.io.File
import java.lang.ref.WeakReference

/** Registro do spike em Android/data/<pacote>/files/out/s7.log (o Kotlin e o Dart escrevem aqui). */
object S7Log {
    @Volatile
    private var file: File? = null

    fun file(ctx: Context): File =
        file ?: File(ctx.getExternalFilesDir(null), "out/s7.log").also {
            it.parentFile?.mkdirs()
            file = it
        }

    fun reset(ctx: Context) = file(ctx).writeText("")

    @Synchronized
    fun write(msg: String) {
        val f = file ?: return
        try {
            f.appendText("${System.currentTimeMillis()} [kt] $msg\n")
        } catch (_: Exception) {
        }
    }
}

/**
 * Engines Flutter do spike. A principal (player) e a da tela de bloqueio saem do mesmo
 * FlutterEngineGroup: a segunda é "derivada" da primeira (divide código e contexto de GPU).
 */
object S7Engines {
    const val GROUP = "s7_group"
    private const val LOCK = "s7_lock"

    fun group(ctx: Context): FlutterEngineGroup {
        val cache = FlutterEngineGroupCache.getInstance()
        return cache.get(GROUP) ?: FlutterEngineGroup(ctx.applicationContext).also { cache.put(GROUP, it) }
    }

    /** Engine da tela de bloqueio: criada uma vez (pré-aquecida) e reaproveitada. */
    fun lock(ctx: Context): FlutterEngine {
        FlutterEngineCache.getInstance().get(LOCK)?.let { return it }
        val t = SystemClock.elapsedRealtime()
        val bundle = FlutterInjector.instance().flutterLoader().findAppBundlePath()
        val engine = group(ctx).createAndRunEngine(
            FlutterEngineGroup.Options(ctx.applicationContext)
                .setDartEntrypoint(DartExecutor.DartEntrypoint(bundle, "lockMain"))
                .setDartEntrypointArgs(listOf("--log=${S7Log.file(ctx).absolutePath}"))
                .setAutomaticallyRegisterPlugins(false)
        )
        FlutterEngineCache.getInstance().put(LOCK, engine)
        S7Log.write("engine da tela de bloqueio criada em ${SystemClock.elapsedRealtime() - t} ms")
        return engine
    }
}

/**
 * Abre a tela de bloqueio do S7 quando a tela apaga (ou acende), conforme o modo:
 *  - overlay / overlay_on: startActivity direto (exige isenção de "abrir em segundo plano");
 *  - fsi / fsi_on: notificação com full-screen intent (o sistema abre a atividade).
 */
object LockController {
    private const val CHANNEL = "s7_lock"
    private const val NOTIF_ID = 77

    private lateinit var app: Context
    private var registered = false
    private var current: WeakReference<Activity>? = null
    private var launchAt = 0L
    private var screenOnAt = 0L

    var mode = "none"
        private set
    var ui = "native"
        private set

    fun enable(ctx: Context, mode: String, ui: String) {
        app = ctx.applicationContext
        this.mode = mode
        this.ui = ui
        if (!registered) {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_USER_PRESENT)
            }
            if (Build.VERSION.SDK_INT >= 33) {
                app.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                app.registerReceiver(receiver, filter)
            }
            registered = true
        }
        if (mode.startsWith("fsi")) {
            app.getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(CHANNEL, "Tela de bloqueio (teste S7)", NotificationManager.IMPORTANCE_HIGH)
            )
        }
        if (ui == "flutter") S7Engines.lock(app)
        S7Log.write("ativado: modo=$mode ui=$ui ${status()}")
    }

    fun status(): String {
        val nm = app.getSystemService(NotificationManager::class.java)
        val fullScreen = if (Build.VERSION.SDK_INT >= 34) nm.canUseFullScreenIntent().toString() else "n/a"
        return "sobreposicao=${Settings.canDrawOverlays(app)} telaCheia=$fullScreen " +
            "notificacoes=${nm.areNotificationsEnabled()} op24=${op(24)} miui10020=${op(10020)} miui10021=${op(10021)}"
    }

    /** Lê uma operação do AppOps pelo código numérico (inclui as próprias da Xiaomi), por reflexão. */
    private fun op(code: Int): String = try {
        val ops = app.getSystemService(AppOpsManager::class.java)
        val check = AppOpsManager::class.java.getMethod(
            "checkOpNoThrow", Int::class.javaPrimitiveType, Int::class.javaPrimitiveType, String::class.java
        )
        when (val r = check.invoke(ops, code, Process.myUid(), app.packageName) as Int) {
            AppOpsManager.MODE_ALLOWED -> "allow"
            AppOpsManager.MODE_IGNORED -> "ignore"
            AppOpsManager.MODE_ERRORED -> "deny"
            AppOpsManager.MODE_DEFAULT -> "default"
            else -> r.toString()
        }
    } catch (e: Throwable) {
        "erro:${e.javaClass.simpleName}"
    }

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(c: Context, i: Intent) {
            val km = c.getSystemService(KeyguardManager::class.java)
            val pm = c.getSystemService(PowerManager::class.java)
            S7Log.write(
                "broadcast ${i.action?.substringAfterLast('.')} bloqueado=${km.isKeyguardLocked} interativo=${pm.isInteractive}"
            )
            when (i.action) {
                Intent.ACTION_SCREEN_OFF -> when (mode) {
                    "overlay" -> launch("SCREEN_OFF")
                    "fsi" -> postFullScreen("SCREEN_OFF")
                }
                Intent.ACTION_SCREEN_ON -> {
                    screenOnAt = SystemClock.elapsedRealtime()
                    when {
                        // Tela acesa sem bloqueio (ex.: apagou há pouco): a notificação de tela
                        // cheia viraria um aviso flutuante por cima do app em uso.
                        mode.endsWith("_on") && !km.isKeyguardLocked -> S7Log.write("tela acesa sem bloqueio: não mostra")
                        mode == "overlay_on" -> launch("SCREEN_ON")
                        mode == "fsi_on" -> postFullScreen("SCREEN_ON")
                    }
                }
                // Só registra: o USER_PRESENT vai para a fila de segundo plano e pode chegar
                // minutos depois (visto no Android 16); fechar a tela por ele fecharia uma
                // tela de bloqueio nova por engano. Quem fecha é o watch() abaixo.
                Intent.ACTION_USER_PRESENT -> Unit
            }
        }
    }

    private fun lockIntent(): Intent =
        Intent(app, if (ui == "flutter") FlutterLockActivity::class.java else NativeLockActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    fun launch(reason: String) {
        launchAt = SystemClock.elapsedRealtime()
        try {
            app.startActivity(lockIntent())
            S7Log.write("startActivity($reason) chamado sem exceção")
        } catch (e: Exception) {
            S7Log.write("startActivity($reason) falhou: $e")
        }
    }

    private fun postFullScreen(reason: String) {
        launchAt = SystemClock.elapsedRealtime()
        val pi = PendingIntent.getActivity(
            app, 0, lockIntent(), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        val n = Notification.Builder(app, CHANNEL)
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentTitle("SoundMix S7")
            .setContentText("Tela de bloqueio ($reason)")
            .setCategory(Notification.CATEGORY_ALARM)
            .setFullScreenIntent(pi, true)
            .setAutoCancel(true)
            .build()
        app.getSystemService(NotificationManager::class.java).notify(NOTIF_ID, n)
        S7Log.write("notificação de tela cheia postada ($reason)")
    }

    /** Chamado pelas telas de bloqueio a cada etapa do ciclo de vida: registra tempos e estado. */
    fun onLockEvent(a: Activity, event: String) {
        val km = a.getSystemService(KeyguardManager::class.java)
        val pm = a.getSystemService(PowerManager::class.java)
        val now = SystemClock.elapsedRealtime()
        S7Log.write(
            "${a.javaClass.simpleName}.$event bloqueado=${km.isKeyguardLocked} interativo=${pm.isInteractive} " +
                "desdeAbertura=${since(now, launchAt)} desdeTelaAcesa=${since(now, screenOnAt)}"
        )
        when (event) {
            "onCreate" -> {
                a.getSystemService(NotificationManager::class.java).cancel(NOTIF_ID)
                current = WeakReference(a)
                sawLocked = km.isKeyguardLocked
            }
            "onResume" -> {
                current = WeakReference(a)
                watch(a, true)
            }
            "onPause" -> watch(a, false)
            "onDestroy" -> if (current?.get() === a) current = null
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private var watcher: Runnable? = null
    private var sawLocked = false

    /**
     * Enquanto a tela do S7 está visível, confere o bloqueio a cada 300 ms: se ela esteve por
     * cima do bloqueio e o celular foi desbloqueado pelo sistema (digital/PIN), ela fecha.
     */
    private fun watch(a: Activity, on: Boolean) {
        watcher?.let { main.removeCallbacks(it) }
        watcher = null
        if (!on) return
        val km = a.getSystemService(KeyguardManager::class.java)
        val r = object : Runnable {
            override fun run() {
                if (a.isFinishing) return
                if (km.isKeyguardLocked) {
                    sawLocked = true
                } else if (sawLocked) {
                    sawLocked = false
                    S7Log.write("desbloqueado pelo sistema: fechando a tela do S7")
                    a.finish()
                    return
                }
                main.postDelayed(this, 300)
            }
        }
        watcher = r
        main.post(r)
    }

    private fun since(now: Long, t: Long) = if (t == 0L) "-" else "${now - t}ms"

    /** Botão "Desbloquear": pede ao sistema para tirar o bloqueio (PIN/digital) e fecha a tela. */
    fun unlock(a: Activity) {
        val km = a.getSystemService(KeyguardManager::class.java)
        if (!km.isKeyguardLocked) {
            S7Log.write("desbloquear: já estava desbloqueado")
            a.finish()
            return
        }
        watch(a, false) // quem fecha agora é o retorno abaixo
        km.requestDismissKeyguard(a, object : KeyguardManager.KeyguardDismissCallback() {
            override fun onDismissSucceeded() {
                S7Log.write("desbloquear: ok")
                a.finish()
            }

            override fun onDismissCancelled() {
                S7Log.write("desbloquear: cancelado pelo usuário")
                watch(a, true)
            }

            override fun onDismissError() {
                S7Log.write("desbloquear: erro")
                watch(a, true)
            }
        })
    }
}
