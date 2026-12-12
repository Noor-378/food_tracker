package com.example.food_tracker.steps

import android.content.Context
import android.content.Intent
import android.os.Build

object StepController {
    fun apply(context: Context) {
        val app = context.applicationContext
        val config = StepStore.config(app)
        if (!config.enabled) {
            StepAlarmReceiver.cancel(app)
            stopService(app)
            StepsWidgetProvider.refreshAll(app)
            return
        }
        StepAlarmReceiver.schedule(app)
        if (config.notify && StepStore.canCount(app)) startService(app) else stopService(app)
        StepCounterService.refresh(app)
        StepsWidgetProvider.refreshAll(app)
    }

    fun status(context: Context): Map<String, Any> = mapOf(
        "supported" to StepStore.isSupported(context),
        "permission" to StepStore.hasActivityPermission(context),
        "notificationPermission" to StepStore.hasNotificationPermission(context),
        "running" to StepCounterService.isRunning,
    )

    private fun startService(context: Context) {
        if (StepCounterService.isRunning) return
        val intent = Intent(context, StepCounterService::class.java)
        runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(intent) else context.startService(intent)
        }
    }

    private fun stopService(context: Context) {
        context.stopService(Intent(context, StepCounterService::class.java))
    }
}
