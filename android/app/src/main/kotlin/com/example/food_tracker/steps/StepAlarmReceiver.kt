package com.example.food_tracker.steps

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.SystemClock
import java.util.Calendar

class StepAlarmReceiver : BroadcastReceiver() {

    companion object {
        private const val ACTION_TICK = "com.example.food_tracker.steps.TICK"
        private const val ACTION_DAY_END = "com.example.food_tracker.steps.DAY_END"
        private const val ACTION_DAY_START = "com.example.food_tracker.steps.DAY_START"

        fun schedule(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            alarms.setInexactRepeating(
                AlarmManager.ELAPSED_REALTIME,
                SystemClock.elapsedRealtime() + AlarmManager.INTERVAL_HOUR,
                AlarmManager.INTERVAL_HOUR,
                pending(context, ACTION_TICK),
            )
            scheduleBoundaries(context)
        }

        fun cancel(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            for (action in listOf(ACTION_TICK, ACTION_DAY_END, ACTION_DAY_START)) alarms.cancel(pending(context, action))
        }

        private fun scheduleBoundaries(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val now = System.currentTimeMillis()
            val dayEnd = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 23)
                set(Calendar.MINUTE, 54)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= now) add(Calendar.DAY_OF_YEAR, 1)
            }
            val dayStart = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val window = 5 * 60 * 1000L
            alarms.setWindow(AlarmManager.RTC_WAKEUP, dayEnd.timeInMillis, window, pending(context, ACTION_DAY_END))
            alarms.setWindow(AlarmManager.RTC_WAKEUP, dayStart.timeInMillis, window, pending(context, ACTION_DAY_START))
        }

        private fun pending(context: Context, action: String): PendingIntent = PendingIntent.getBroadcast(
            context,
            action.hashCode(),
            Intent(context, StepAlarmReceiver::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (!StepStore.config(context).enabled) {
            cancel(context)
            return
        }
        if (intent.action == ACTION_DAY_END || intent.action == ACTION_DAY_START) scheduleBoundaries(context)
        val result = goAsync()
        StepReader.readOnce(context) {
            StepsWidgetProvider.refreshAll(context)
            StepCounterService.refresh(context)
            result.finish()
        }
    }
}
