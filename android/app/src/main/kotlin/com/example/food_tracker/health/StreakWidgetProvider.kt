package com.example.food_tracker.health

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.util.TypedValue
import android.widget.RemoteViews
import com.example.food_tracker.R
import java.util.Calendar

class StreakWidgetProvider : AppWidgetProvider() {

    private class Snapshot(
        val data: StreakData,
        val day: StreakDay,
        val rtl: Boolean,
        val night: Boolean,
    )

    companion object {
        const val ACTION_MIDNIGHT = "com.example.food_tracker.health.STREAK_MIDNIGHT"
        private const val ALARM_CODE = 4301
        private const val OPEN_CODE = 7
        private const val DOT_COUNT = 7

        private val DOT_IDS = intArrayOf(
            R.id.streak_dot_0, R.id.streak_dot_1, R.id.streak_dot_2, R.id.streak_dot_3,
            R.id.streak_dot_4, R.id.streak_dot_5, R.id.streak_dot_6,
        )
        private val DAY_IDS = intArrayOf(
            R.id.streak_day_0, R.id.streak_day_1, R.id.streak_day_2, R.id.streak_day_3,
            R.id.streak_day_4, R.id.streak_day_5, R.id.streak_day_6,
        )

        private fun keyOf(calendar: Calendar): Int =
            calendar.get(Calendar.YEAR) * 10000 + (calendar.get(Calendar.MONTH) + 1) * 100 + calendar.get(Calendar.DAY_OF_MONTH)

        private fun pick(data: StreakData, context: Context): StreakDay {
            val today = keyOf(Calendar.getInstance())
            val stored = data.dayKey
            if (stored != null && data.days.isNotEmpty()) {
                val cursor = Calendar.getInstance().apply {
                    clear()
                    set(stored / 10000, stored / 100 % 100 - 1, stored % 100)
                }
                for (day in data.days) {
                    if (keyOf(cursor) == today) return day
                    cursor.add(Calendar.DAY_OF_MONTH, 1)
                }
                if (today < stored) return data.days.first()
            }
            return StreakDay(
                current = 0,
                done = false,
                atRisk = false,
                dots = "m".repeat(DOT_COUNT - 1) + "p",
                weekdays = emptyList(),
                status = "",
            )
        }

        private fun snapshot(context: Context): Snapshot {
            val data = HealthWidgetStore.streak(context)
            return Snapshot(data, pick(data, context), HealthWidgetUi.rtl(context, data.rtl), HealthWidgetUi.night(context))
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, StreakWidgetProvider::class.java))
            if (ids.isEmpty()) {
                cancelMidnight(context)
                return
            }
            val snapshot = snapshot(context)
            for (id in ids) {
                manager.updateAppWidget(id, HealthWidgetUi.views(manager.getAppWidgetOptions(id)) { build(context, it, snapshot) })
            }
            scheduleMidnight(context)
        }

        private fun build(context: Context, tier: WidgetTier, snapshot: Snapshot): RemoteViews {
            val data = snapshot.data
            val labels = data.labels
            val day = snapshot.day
            val layout = if (tier.mini) {
                if (snapshot.rtl) R.layout.streak_widget_mini_rtl else R.layout.streak_widget_mini_ltr
            } else {
                if (snapshot.rtl) R.layout.streak_widget_rtl else R.layout.streak_widget_ltr
            }
            val views = RemoteViews(context.packageName, layout)
            val streakColor = context.getColor(R.color.widget_streak)
            val muted = context.getColor(R.color.widget_muted)

            views.setTextViewText(R.id.streak_value, day.current.toString())
            views.setTextViewText(R.id.streak_unit, labels.get(context, "unit", R.string.streak_days))

            val dotSize = (if (tier.mini) 8f else 18f) * tier.scale
            for (index in 0 until DOT_COUNT) {
                val code = day.dots.getOrNull(index) ?: 'm'
                val dotId = DOT_IDS[index]
                views.setInt(
                    dotId,
                    "setBackgroundResource",
                    when (code) {
                        'd' -> R.drawable.widget_streak_dot_done
                        'f' -> R.drawable.widget_streak_dot_frozen
                        'p' -> R.drawable.widget_streak_dot_pending
                        else -> R.drawable.widget_streak_dot_missed
                    },
                )
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    views.setViewLayoutWidth(dotId, dotSize, TypedValue.COMPLEX_UNIT_DIP)
                    views.setViewLayoutHeight(dotId, dotSize, TypedValue.COMPLEX_UNIT_DIP)
                }
                if (!tier.mini) {
                    views.setTextViewText(dotId, if (code == 'd') "✓" else "")
                    views.setTextColor(dotId, context.getColor(R.color.widget_on_streak))
                    HealthWidgetUi.text(views, dotId, 10f, tier)
                    val dayId = DAY_IDS[index]
                    views.setTextViewText(dayId, day.weekdays.getOrNull(index) ?: "")
                    views.setTextColor(dayId, if (index == DOT_COUNT - 1) streakColor else muted)
                    HealthWidgetUi.text(views, dayId, 9f, tier)
                }
            }

            if (!tier.mini) {
                views.setTextViewText(R.id.streak_title, labels.get(context, "title", R.string.streak_title))
                HealthWidgetUi.accent(data.color, snapshot.night)?.let { views.setTextColor(R.id.streak_title, it) }
                val best = labels.opt("best") ?: ""
                views.setTextViewText(R.id.streak_best, best)
                views.setViewVisibility(R.id.streak_best, HealthWidgetUi.visible(best.isNotEmpty() && data.longest > 0))
                views.setTextViewText(R.id.streak_status, day.status)
                views.setTextColor(
                    R.id.streak_status,
                    when {
                        day.done -> context.getColor(R.color.widget_success)
                        day.atRisk -> streakColor
                        else -> muted
                    },
                )
                views.setViewVisibility(
                    R.id.streak_status,
                    HealthWidgetUi.visible(tier.status && day.current > 0 && day.status.isNotEmpty()),
                )
                HealthWidgetUi.text(views, R.id.streak_title, 13f, tier)
                HealthWidgetUi.text(views, R.id.streak_best, 11f, tier)
                HealthWidgetUi.text(views, R.id.streak_status, 11f, tier)
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val flame = (if (tier.mini) 16f else 24f) * tier.scale
                views.setViewLayoutWidth(R.id.streak_flame, flame, TypedValue.COMPLEX_UNIT_DIP)
                views.setViewLayoutHeight(R.id.streak_flame, flame, TypedValue.COMPLEX_UNIT_DIP)
            }
            HealthWidgetUi.text(views, R.id.streak_value, if (tier.mini) 17f else 26f, tier)
            HealthWidgetUi.text(views, R.id.streak_unit, if (tier.mini) 10f else 11f, tier)
            HealthWidgetUi.pad(context, views, R.id.streak_root, tier)
            HealthWidgetUi.openApp(context, views, R.id.streak_root, OPEN_CODE)
            return views
        }

        private fun midnightIntent(context: Context): PendingIntent {
            val intent = Intent(context, StreakWidgetProvider::class.java).setAction(ACTION_MIDNIGHT)
            return PendingIntent.getBroadcast(
                context,
                ALARM_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        private fun scheduleMidnight(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_MONTH, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 5)
                set(Calendar.MILLISECOND, 0)
            }
            runCatching { alarms.set(AlarmManager.RTC, next.timeInMillis, midnightIntent(context)) }
        }

        private fun cancelMidnight(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            runCatching { alarms.cancel(midnightIntent(context)) }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_MIDNIGHT) {
            refreshAll(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        refreshAll(context)
    }

    override fun onDisabled(context: Context) {
        cancelMidnight(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        val snapshot = snapshot(context)
        appWidgetManager.updateAppWidget(appWidgetId, HealthWidgetUi.views(newOptions) { build(context, it, snapshot) })
    }
}
