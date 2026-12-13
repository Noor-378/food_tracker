package com.example.food_tracker.steps

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock

class Throttle(private val intervalMs: Long, private val action: () -> Unit) {
    private val handler = Handler(Looper.getMainLooper())
    private var lastRun = 0L
    private var scheduled = false
    private val runner = Runnable {
        scheduled = false
        run()
    }

    fun request() {
        handler.post {
            if (scheduled) return@post
            val wait = lastRun + intervalMs - SystemClock.elapsedRealtime()
            if (wait <= 0L) {
                run()
            } else {
                scheduled = true
                handler.postDelayed(runner, wait)
            }
        }
    }

    fun now() {
        handler.post {
            handler.removeCallbacks(runner)
            scheduled = false
            run()
        }
    }

    fun cancel() {
        handler.removeCallbacks(runner)
        scheduled = false
    }

    private fun run() {
        lastRun = SystemClock.elapsedRealtime()
        action()
    }
}

object StepUi {
    private const val WIDGET_INTERVAL_MS = 5_000L

    @Volatile
    private var appContext: Context? = null

    private val widgets = Throttle(WIDGET_INTERVAL_MS) {
        appContext?.let { StepsWidgetProvider.refreshAll(it, force = false) }
    }

    fun isInteractive(context: Context): Boolean =
        (context.getSystemService(Context.POWER_SERVICE) as? PowerManager)?.isInteractive ?: true

    fun requestWidgets(context: Context) {
        appContext = context.applicationContext
        if (isInteractive(context)) widgets.request()
    }

    fun widgetsNow(context: Context) {
        appContext = context.applicationContext
        widgets.now()
    }
}
