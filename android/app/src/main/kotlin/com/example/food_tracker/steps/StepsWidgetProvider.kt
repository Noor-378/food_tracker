package com.example.food_tracker.steps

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
import java.util.Locale

class StepsWidgetProvider : AppWidgetProvider() {

    private class Tier(val width: Float, val height: Float, val scale: Float, val compact: Boolean)

    private class Snapshot(
        val config: StepConfig,
        val steps: Int,
        val counting: Boolean,
        val rtl: Boolean,
        val night: Boolean,
        val format: NumberFormat,
    ) {
        val signature = listOf(config, steps, counting, rtl, night).hashCode()
    }

    companion object {
        private val TIERS = listOf(
            Tier(90f, 40f, 0.62f, true),
            Tier(90f, 70f, 0.8f, true),
            Tier(90f, 100f, 0.9f, false),
            Tier(90f, 130f, 1f, false),
            Tier(160f, 170f, 1.25f, false),
            Tier(200f, 230f, 1.5f, false),
        )

        @Volatile
        private var lastSignature: Int? = null

        private fun snapshot(context: Context): Snapshot {
            val config = StepStore.config(context)
            return Snapshot(
                config = config,
                steps = StepStore.today(context),
                counting = config.enabled && StepStore.hasActivityPermission(context),
                rtl = config.rtl ?: (context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL),
                night = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
                    Configuration.UI_MODE_NIGHT_YES,
                format = NumberFormat.getIntegerInstance(Locale.getDefault()),
            )
        }

        fun refreshAll(context: Context, force: Boolean = true) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, StepsWidgetProvider::class.java))
            if (ids.isEmpty()) return
            val snapshot = snapshot(context)
            if (!force && snapshot.signature == lastSignature) return
            lastSignature = snapshot.signature
            for (id in ids) manager.updateAppWidget(id, viewsFor(context, manager.getAppWidgetOptions(id), snapshot))
        }

        private fun viewsFor(context: Context, options: Bundle?, snapshot: Snapshot = snapshot(context)): RemoteViews {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                return RemoteViews(TIERS.associate { SizeF(it.width, it.height) to build(context, it, snapshot) })
            }
            val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
            val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
            if (width <= 0 || height <= 0) return build(context, TIERS[3], snapshot)
            val tier = TIERS.lastOrNull { it.width <= width && it.height <= height } ?: TIERS.first()
            return build(context, tier, snapshot)
        }

        private fun build(context: Context, tier: Tier, snapshot: Snapshot): RemoteViews {
            val config = snapshot.config
            val rtl = snapshot.rtl
            val views = RemoteViews(context.packageName, if (rtl) R.layout.steps_widget_rtl else R.layout.steps_widget_ltr)
            val format = snapshot.format
            val steps = snapshot.steps
            val goal = config.goal
            val percent = if (goal > 0) (steps.toLong() * 100 / goal).toInt() else 0
            val reached = goal in 1..steps
            val counting = snapshot.counting

            views.setTextViewText(R.id.steps_title, config.label(context, "title", R.string.steps_title))
            accent(config.color, snapshot.night)?.let { views.setTextColor(R.id.steps_title, it) }
            views.setTextViewText(R.id.steps_count, format.format(steps))
            views.setTextViewText(
                R.id.steps_goal,
                "/ ${format.format(goal)} ${config.label(context, "unit", R.string.steps_unit)}",
            )
            views.setTextViewText(R.id.steps_percent, "$percent%")
            views.setProgressBar(R.id.steps_progress, 100, percent.coerceIn(0, 100), false)
            val status = when {
                !counting -> config.label(context, "off", R.string.steps_off)
                reached -> config.label(context, "reached", R.string.steps_reached)
                else -> ""
            }
            views.setTextViewText(R.id.steps_status, status)
            views.setTextColor(
                R.id.steps_status,
                context.getColor(if (reached && counting) R.color.widget_success else R.color.widget_muted),
            )
            views.setViewVisibility(R.id.steps_status, if (status.isEmpty()) View.GONE else View.VISIBLE)

            scale(context, views, tier)
            views.setOnClickPendingIntent(
                R.id.steps_root,
                PendingIntent.getActivity(
                    context,
                    1,
                    Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                ),
            )
            return views
        }

        private fun scale(context: Context, views: RemoteViews, tier: Tier) {
            val factor = tier.scale
            fun size(id: Int, base: Float) = views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, base * factor)
            size(R.id.steps_title, 13f)
            size(R.id.steps_percent, 11f)
            size(R.id.steps_count, if (tier.compact) 22f else 26f)
            size(R.id.steps_goal, 11f)
            size(R.id.steps_status, 11f)
            val density = context.resources.displayMetrics.density
            val horizontal = (14f * factor * density).toInt()
            val vertical = (12f * factor * density).toInt()
            views.setViewPadding(R.id.steps_root, horizontal, vertical, horizontal, vertical)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                views.setViewLayoutHeight(R.id.steps_progress, 8f * factor, TypedValue.COMPLEX_UNIT_DIP)
                views.setViewLayoutMargin(R.id.steps_count, RemoteViews.MARGIN_TOP, 6f * factor, TypedValue.COMPLEX_UNIT_DIP)
                views.setViewLayoutMargin(R.id.steps_progress, RemoteViews.MARGIN_TOP, 8f * factor, TypedValue.COMPLEX_UNIT_DIP)
                views.setViewLayoutMargin(R.id.steps_status, RemoteViews.MARGIN_TOP, 6f * factor, TypedValue.COMPLEX_UNIT_DIP)
            }
        }

        private fun accent(color: Int?, night: Boolean): Int? {
            color ?: return null
            if (!night) return color
            fun mix(a: Int) = (a + (255 - a) * 0.55f).toInt()
            return Color.rgb(mix(Color.red(color)), mix(Color.green(color)), mix(Color.blue(color)))
        }
    }

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        refreshAll(context)
        if (!StepStore.canCount(context)) return
        val result = goAsync()
        StepReader.readOnce(context) {
            refreshAll(context)
            result.finish()
        }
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
