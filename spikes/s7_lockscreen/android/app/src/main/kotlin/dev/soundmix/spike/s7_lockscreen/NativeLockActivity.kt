// SPDX-License-Identifier: GPL-3.0-or-later
package dev.soundmix.spike.s7_lockscreen

import android.app.Activity
import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.os.Bundle
import android.os.SystemClock
import android.view.Choreographer
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextClock
import android.widget.TextView
import kotlin.math.sin
import kotlin.random.Random

/** Tela de bloqueio mínima em Android puro: relógio, faixa, barras animadas e "Desbloquear". */
class NativeLockActivity : Activity() {
    private lateinit var bars: BarsView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setShowWhenLocked(true)
        setTurnScreenOn(false)
        val dp = resources.displayMetrics.density
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.BLACK)
            setPadding((24 * dp).toInt(), (56 * dp).toInt(), (24 * dp).toInt(), (32 * dp).toInt())
        }
        root.addView(TextClock(this).apply {
            format24Hour = "HH:mm"
            format12Hour = "HH:mm"
            textSize = 80f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
        })
        root.addView(TextClock(this).apply {
            format24Hour = "EEEE, d 'de' MMMM"
            format12Hour = format24Hour
            textSize = 18f
            setTextColor(Color.LTGRAY)
            gravity = Gravity.CENTER
        })
        root.addView(TextView(this).apply {
            text = "Fade — Alan Walker\nteste S7 · tela nativa"
            textSize = 18f
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, (32 * dp).toInt(), 0, (16 * dp).toInt())
        })
        bars = BarsView(this) { fps -> S7Log.write("tela nativa: $fps quadros/s") }
        root.addView(bars, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))
        root.addView(
            Button(this).apply {
                text = "Desbloquear"
                setOnClickListener { LockController.unlock(this@NativeLockActivity) }
            },
            LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT)
                .apply { topMargin = (24 * dp).toInt() }
        )
        setContentView(root)
        LockController.onLockEvent(this, "onCreate")
    }

    override fun onResume() {
        super.onResume()
        bars.start()
        LockController.onLockEvent(this, "onResume")
    }

    override fun onPause() {
        bars.stop()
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

/** Barras sintéticas (sem áudio) redesenhadas a cada quadro da tela; mede quadros por segundo. */
class BarsView(ctx: Context, private val onFps: (Int) -> Unit) : View(ctx), Choreographer.FrameCallback {
    private val count = 32
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = 0xFF9D8CFF.toInt() }
    private val phase = FloatArray(count) { Random.nextFloat() * 6.28f }
    private var running = false
    private var frames = 0
    private var second = 0L

    fun start() {
        if (running) return
        running = true
        frames = 0
        second = SystemClock.elapsedRealtime()
        Choreographer.getInstance().postFrameCallback(this)
    }

    fun stop() {
        running = false
        Choreographer.getInstance().removeFrameCallback(this)
    }

    override fun doFrame(frameTimeNanos: Long) {
        if (!running) return
        frames++
        val now = SystemClock.elapsedRealtime()
        if (now - second >= 1000) {
            onFps(frames)
            frames = 0
            second = now
        }
        invalidate()
        Choreographer.getInstance().postFrameCallback(this)
    }

    override fun onDraw(canvas: Canvas) {
        val t = SystemClock.elapsedRealtime() / 1000f
        val w = width.toFloat() / count
        for (i in 0 until count) {
            val level = 0.15f + 0.85f * (0.5f + 0.5f * sin(t * (2f + i * 0.15f) + phase[i]))
            val h = level * height * (1f - i / (count * 1.6f))
            canvas.drawRoundRect(i * w + 2, height - h, (i + 1) * w - 2, height.toFloat(), 6f, 6f, paint)
        }
    }
}
