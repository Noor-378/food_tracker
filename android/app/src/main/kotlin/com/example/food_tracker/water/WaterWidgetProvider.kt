package com.example.food_tracker.water

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.example.food_tracker.MainActivity
import com.example.food_tracker.R
import java.text.NumberFormat
import java.util.Calendar
import java.util.Locale

class WaterWidgetProvider : AppWidgetProvider() {

    private enum class Kind { MINI, MAIN }

    private class Tier(
        val width: Float,
        val height: Float,
        val kind: Kind,
        val scale: Float,
        val buttons: Int,
        val glasses: Boolean = false,
        val status: Boolean = false,
    )

    private class Snapshot(
        val config: WaterConfig,
        val totalMl: Int,
        val rtl: Boolean,
        val night: Boolean,
        val format: NumberFormat,
    )

    companion object {
        const val ACTION_ADD = "com.example.food_tracker.water.ADD"
        const val EXTRA_AMOUNT = "amount_ml"
        private const val GLASSES = 8

        private val GLASS_IDS = intArrayOf(
            R.id.water_glass_0, R.id.water_glass_1, R.id.water_glass_2, R.id.water_glass_3,
            R.id.water_glass_4, R.id.water_glass_5, R.id.water_glass_6, R.id.water_glass_7,
        )

        private val TIERS = listOf(
            Tier(90f, 40f, Kind.MINI, 0.85f, 1),
            Tier(170f, 40f, Kind.MINI, 1f, 2),
            Tier(90f, 85f, Kind.MAIN, 0.8f, 1),
            Tier(90f, 115f, Kind.MAIN, 0.9f, 1, status = true),
            Tier(140f, 100f, Kind.MAIN, 0.95f, 2),
            Tier(140f, 140f, Kind.MAIN, 1f, 2, glasses = true, status = true),
            Tier(220f, 150f, Kind.MAIN, 1.05f, 2, glasses = true, status = true),
            Tier(250f, 200f, Kind.MAIN, 1.2f, 2, glasses = true, status = true),
            Tier(300f, 260f, Kind.MAIN, 1.4f, 2, glasses = true, status = true),
        )

        private fun snapshot(context: Context): Snapshot {
            val config = WaterWidgetStore.config(context)
            return Snapshot(
                config = config,
                totalMl = WaterWidgetStore.todayMl(context, config),
                rtl = config.rtl ?: (context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL),
                night = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                    Configuration.UI_MODE_NIGHT_YES,
                format = NumberFormat.getIntegerInstance(Locale.getDefault()),
            )
        }

        fun refreshAll(context: Context, scheduleMidnight: Boolean = true) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, WaterWidgetProvider::class.java))
            if (ids.isEmpty()) return
            val snapshot = snapshot(context)
            for (id in ids) manager.updateAppWidget(id, viewsFor(context, manager.getAppWidgetOptions(id), snapshot))
            if (scheduleMidnight) scheduleMidnight(context, ids)
        }

        private fun viewsFor(context: Context, options: Bundle?, snapshot: Snapshot = snapshot(context)): RemoteViews {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                return RemoteViews(TIERS.associate { SizeF(it.width, it.height) to build(context, it, snapshot) })
            }
            val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
            val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
            if (width <= 0 || height <= 0) return build(context, TIERS[5], snapshot)
            val tier = TIERS.lastOrNull { it.width <= width && it.height <= height } ?: TIERS.first()
            return build(context, tier, snapshot)
        }

        private fun build(context: Context, tier: Tier, snapshot: Snapshot): RemoteViews {
            val config = snapshot.config
            val rtl = snapshot.rtl
            val layout = when (tier.kind) {
                Kind.MINI -> if (rtl) R.layout.water_widget_mini_rtl else R.layout.water_widget_mini_ltr
                Kind.MAIN -> if (rtl) R.layout.water_widget_rtl else R.layout.water_widget_ltr
            }
            val views = RemoteViews(context.packageName, layout)
            val format = snapshot.format
            val total = snapshot.totalMl
            val goal = config.goalMl
            val percent = if (goal > 0) (total.toLong() * 100 / goal).toInt() else 0
            val reached = goal in 1..total
            val unit = config.label(context, "unit", R.string.water_unit)
            val water = context.getColor(R.color.widget_water)

            views.setTextViewText(R.id.water_amount, format.format(total))
            views.setTextViewText(R.id.water_goal, "/ ${format.format(goal)} $unit")
            views.setProgressBar(R.id.water_progress, 100, percent.coerceIn(0, 100), false)

            if (tier.kind == Kind.MAIN) {
                views.setTextViewText(R.id.water_title, config.label(context, "title", R.string.water_title))
                val main = accent(config.color, snapshot.night)
                main?.let { views.setTextColor(R.id.water_title, it) }
                views.setTextViewText(R.id.water_percent, "$percent%")
                views.setTextColor(R.id.water_percent, if (reached) context.getColor(R.color.widget_success) else main ?: water)
                val status = if (reached) {
                    config.label(context, "reached", R.string.water_reached)
                } else {
                    config.label(context, "remaining", R.string.water_remaining)
                        .replace("{amount}", "${format.format(goal - total)} $unit")
                }
                views.setTextViewText(R.id.water_status, status)
                views.setTextColor(
                    R.id.water_status,
                    context.getColor(if (reached) R.color.widget_success else R.color.widget_muted),
                )
                views.setViewVisibility(R.id.water_status, if (tier.status) View.VISIBLE else View.GONE)
                views.setViewVisibility(R.id.water_glasses, if (tier.glasses) View.VISIBLE else View.GONE)
                if (tier.glasses) {
                    val filled = if (goal > 0) ((total.toLong() * GLASSES) / goal).toInt().coerceIn(0, GLASSES) else 0
                    GLASS_IDS.forEachIndexed { index, id ->
                        views.setImageViewResource(
                            id,
                            if (index < filled) R.drawable.ic_widget_drop_full else R.drawable.ic_widget_drop_empty,
                        )
                    }
                }
            }

            bindButton(context, views, R.id.water_add_first, config.amounts.getOrNull(0), unit, format, tier.buttons >= 1)
            bindButton(context, views, R.id.water_add_second, config.amounts.getOrNull(1), unit, format, tier.buttons >= 2)

            scale(context, views, tier)
            views.setOnClickPendingIntent(
                R.id.water_root,
                PendingIntent.getActivity(
                    context,
                    2,
                    Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
            return views
        }

        private fun bindButton(
            context: Context,
            views: RemoteViews,
            id: Int,
            amount: Int?,
            unit: String,
            format: NumberFormat,
            visible: Boolean,
        ) {
            if (amount == null || !visible) {
                views.setViewVisibility(id, View.GONE)
                return
            }
            views.setViewVisibility(id, View.VISIBLE)
            views.setTextViewText(id, "+${format.format(amount)} $unit")
            val intent = Intent(context, WaterWidgetProvider::class.java)
                .setAction(ACTION_ADD)
                .putExtra(EXTRA_AMOUNT, amount)
            views.setOnClickPendingIntent(
                id,
                PendingIntent.getBroadcast(
                    context,
                    4100 + amount,
                    intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
        }

        private fun scale(context: Context, views: RemoteViews, tier: Tier) {
            val factor = tier.scale
            fun size(id: Int, base: Float) = views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, base * factor)
            val mini = tier.kind == Kind.MINI
            size(R.id.water_amount, if (mini) 17f else 26f)
            size(R.id.water_goal, if (mini) 10f else 11f)
            size(R.id.water_add_first, if (mini) 11f else 12f)
            size(R.id.water_add_second, if (mini) 11f else 12f)
            if (!mini) {
                size(R.id.water_title, 13f)
                size(R.id.water_percent, 12f)
                size(R.id.water_status, 11f)
            }
            val density = context.resources.displayMetrics.density
            val horizontal = ((if (mini) 10f else 14f) * factor * density).toInt()
            val vertical = ((if (mini) 6f else 12f) * factor * density).toInt()
            views.setViewPadding(R.id.water_root, horizontal, vertical, horizontal, vertical)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                views.setViewLayoutHeight(R.id.water_progress, (if (mini) 5f else 8f) * factor, TypedValue.COMPLEX_UNIT_DIP)
                if (!mini) {
                    views.setViewLayoutHeight(R.id.water_glasses, 18f * factor, TypedValue.COMPLEX_UNIT_DIP)
                    views.setViewLayoutHeight(R.id.water_buttons, 34f * factor, TypedValue.COMPLEX_UNIT_DIP)
                } else {
                    views.setViewLayoutHeight(R.id.water_add_first, 28f * factor, TypedValue.COMPLEX_UNIT_DIP)
                    views.setViewLayoutHeight(R.id.water_add_second, 28f * factor, TypedValue.COMPLEX_UNIT_DIP)
                }
            }
        }

        private fun accent(color: Int?, night: Boolean): Int? {
            color ?: return null
            if (!night) return color
            fun mix(a: Int) = (a + (255 - a) * 0.55f).toInt()
            return Color.rgb(mix(Color.red(color)), mix(Color.green(color)), mix(Color.blue(color)))
        }

        private fun scheduleMidnight(context: Context, ids: IntArray) {
            val alarms = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val intent = Intent(context, WaterWidgetProvider::class.java)
                .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            val pending = PendingIntent.getBroadcast(
                context,
                4099,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val next = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 1)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            runCatching { alarms.set(AlarmManager.RTC, next.timeInMillis, pending) }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_ADD) {
            val amount = intent.getIntExtra(EXTRA_AMOUNT, 0)
            if (WaterWidgetStore.add(context, amount)) refreshAll(context, scheduleMidnight = false)
            return
        }
        super.onReceive(context, intent)
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        refreshAll(context)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        appWidgetManager.updateAppWidget(appWidgetId, viewsFor(context, newOptions))
    }
}
