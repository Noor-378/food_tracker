package com.example.food_tracker.health

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.SystemClock
import android.widget.RemoteViews
import com.example.food_tracker.R

class FastingWidgetProvider : AppWidgetProvider() {

    private class Snapshot(
        val data: FastingData,
        val elapsed: Long,
        val rtl: Boolean,
        val night: Boolean,
    )

    companion object {
        const val ACTION_TICK = "com.example.food_tracker.health.FASTING_TICK"
        private const val ALARM_CODE = 4201
        private const val OPEN_CODE = 5
        private const val TICK = 15 * 60_000L

        private fun snapshot(context: Context): Snapshot {
            val data = HealthWidgetStore.fasting(context)
            val start = data.startMillis
            val elapsed = if (start == null) 0L else (System.currentTimeMillis() - start).coerceAtLeast(0L)
            return Snapshot(data, elapsed, HealthWidgetUi.rtl(context, data.rtl), HealthWidgetUi.night(context))
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, FastingWidgetProvider::class.java))
            if (ids.isEmpty()) {
                cancelTick(context)
                return
            }
            val snapshot = snapshot(context)
            for (id in ids) {
                manager.updateAppWidget(id, HealthWidgetUi.views(manager.getAppWidgetOptions(id)) { build(context, it, snapshot) })
            }
            scheduleTick(context, snapshot)
        }

        private fun build(context: Context, tier: WidgetTier, snapshot: Snapshot): RemoteViews {
            val data = snapshot.data
            val labels = data.labels
            val layout = if (tier.mini) {
                if (snapshot.rtl) R.layout.fasting_widget_mini_rtl else R.layout.fasting_widget_mini_ltr
            } else {
                if (snapshot.rtl) R.layout.fasting_widget_rtl else R.layout.fasting_widget_ltr
            }
            val views = RemoteViews(context.packageName, layout)
            val active = data.active
            val percent = if (active) (snapshot.elapsed * 100 / data.targetMillis).toInt() else 0
            val reached = active && snapshot.elapsed >= data.targetMillis
            val fasting = context.getColor(R.color.widget_fasting)
            val success = context.getColor(R.color.widget_success)

            views.setViewVisibility(R.id.fasting_timer, HealthWidgetUi.visible(active))
            views.setViewVisibility(R.id.fasting_idle, HealthWidgetUi.visible(!active))
            views.setChronometer(R.id.fasting_timer, SystemClock.elapsedRealtime() - snapshot.elapsed, null, active)
            views.setTextViewText(R.id.fasting_idle, labels.get(context, "idle", R.string.fasting_idle))
            val goal = labels.opt("goal")
            views.setTextViewText(R.id.fasting_goal, goal ?: "")
            views.setViewVisibility(R.id.fasting_goal, HealthWidgetUi.visible(active && goal != null))
            views.setProgressBar(R.id.fasting_progress, 100, percent.coerceIn(0, 100), false)
            views.setTextViewText(R.id.fasting_percent, "$percent%")
            views.setTextColor(R.id.fasting_percent, if (reached) success else fasting)
            views.setViewVisibility(R.id.fasting_percent, HealthWidgetUi.visible(active))

            if (!tier.mini) {
                views.setTextViewText(R.id.fasting_title, labels.get(context, "title", R.string.fasting_title))
                HealthWidgetUi.accent(data.color, snapshot.night)?.let { views.setTextColor(R.id.fasting_title, it) }
                val status = when {
                    reached -> labels.get(context, "reached", R.string.fasting_reached)
                    active -> labels.opt("ends") ?: ""
                    else -> labels.get(context, "hint", R.string.fasting_hint)
                }
                views.setTextViewText(R.id.fasting_status, status)
                views.setTextColor(
                    R.id.fasting_status,
                    if (reached) success else context.getColor(R.color.widget_muted),
                )
                views.setViewVisibility(R.id.fasting_status, HealthWidgetUi.visible(tier.status && status.isNotEmpty()))
            }

            HealthWidgetUi.text(views, R.id.fasting_timer, if (tier.mini) 17f else 26f, tier)
            HealthWidgetUi.text(views, R.id.fasting_idle, if (tier.mini) 13f else 18f, tier)
            HealthWidgetUi.text(views, R.id.fasting_goal, if (tier.mini) 10f else 11f, tier)
            HealthWidgetUi.text(views, R.id.fasting_percent, if (tier.mini) 11f else 12f, tier)
            if (!tier.mini) {
                HealthWidgetUi.text(views, R.id.fasting_title, 13f, tier)
                HealthWidgetUi.text(views, R.id.fasting_status, 11f, tier)
            }
            HealthWidgetUi.frame(context, views, R.id.fasting_root, R.id.fasting_progress, tier)
            HealthWidgetUi.openApp(context, views, R.id.fasting_root, OPEN_CODE)
            return views
        }

        private fun tickIntent(context: Context): PendingIntent {
            val intent = Intent(context, FastingWidgetProvider::class.java).setAction(ACTION_TICK)
            return PendingIntent.getBroadcast(
                context,
                ALARM_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        private fun scheduleTick(context: Context, snapshot: Snapshot) {
            val data = snapshot.data
            if (!data.active || snapshot.elapsed >= data.targetMillis) {
                cancelTick(context)
                return
            }
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val untilTarget = data.targetMillis - snapshot.elapsed
            val delay = minOf(TICK, untilTarget + 1_000L)
            runCatching { alarms.set(AlarmManager.RTC, System.currentTimeMillis() + delay, tickIntent(context)) }
        }

        private fun cancelTick(context: Context) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            runCatching { alarms.cancel(tickIntent(context)) }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_TICK) {
            refreshAll(context)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        refreshAll(context)
    }

    override fun onDisabled(context: Context) {
        cancelTick(context)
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
