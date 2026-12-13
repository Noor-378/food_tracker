package com.example.food_tracker.health

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.os.Bundle
import android.widget.RemoteViews
import com.example.food_tracker.R

class WeightWidgetProvider : AppWidgetProvider() {

    private class Snapshot(val data: WeightData, val rtl: Boolean, val night: Boolean)

    companion object {
        private const val OPEN_CODE = 6

        private fun snapshot(context: Context): Snapshot {
            val data = HealthWidgetStore.weight(context)
            return Snapshot(data, HealthWidgetUi.rtl(context, data.rtl), HealthWidgetUi.night(context))
        }

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, WeightWidgetProvider::class.java))
            if (ids.isEmpty()) return
            val snapshot = snapshot(context)
            for (id in ids) {
                manager.updateAppWidget(id, HealthWidgetUi.views(manager.getAppWidgetOptions(id)) { build(context, it, snapshot) })
            }
        }

        private fun build(context: Context, tier: WidgetTier, snapshot: Snapshot): RemoteViews {
            val data = snapshot.data
            val labels = data.labels
            val layout = if (tier.mini) {
                if (snapshot.rtl) R.layout.weight_widget_mini_rtl else R.layout.weight_widget_mini_ltr
            } else {
                if (snapshot.rtl) R.layout.weight_widget_rtl else R.layout.weight_widget_ltr
            }
            val views = RemoteViews(context.packageName, layout)
            val value = data.value
            val muted = context.getColor(R.color.widget_muted)
            val success = context.getColor(R.color.widget_success)

            views.setTextViewText(R.id.weight_value, value ?: context.getString(R.string.widget_empty))
            views.setTextViewText(R.id.weight_unit, if (value == null) "" else data.unit)
            views.setTextViewText(R.id.weight_change, data.change ?: "")
            views.setTextColor(
                R.id.weight_change,
                when (data.trend) {
                    "good" -> success
                    "bad" -> context.getColor(R.color.widget_warning)
                    else -> muted
                },
            )
            views.setViewVisibility(R.id.weight_change, HealthWidgetUi.visible(value != null && data.change != null))
            val progress = data.progress
            views.setViewVisibility(R.id.weight_progress, HealthWidgetUi.visible(value != null && progress != null))
            views.setProgressBar(R.id.weight_progress, 100, progress ?: 0, false)

            if (!tier.mini) {
                views.setTextViewText(R.id.weight_title, labels.get(context, "title", R.string.weight_title))
                HealthWidgetUi.accent(data.color, snapshot.night)?.let { views.setTextColor(R.id.weight_title, it) }
                val status = data.status ?: context.getString(R.string.weight_hint)
                views.setTextViewText(R.id.weight_status, status)
                views.setTextColor(R.id.weight_status, if (data.reached) success else muted)
                views.setViewVisibility(R.id.weight_status, HealthWidgetUi.visible(tier.status && status.isNotEmpty()))
                HealthWidgetUi.text(views, R.id.weight_title, 13f, tier)
                HealthWidgetUi.text(views, R.id.weight_status, 11f, tier)
            }

            HealthWidgetUi.text(views, R.id.weight_value, if (tier.mini) 17f else 26f, tier)
            HealthWidgetUi.text(views, R.id.weight_unit, if (tier.mini) 10f else 11f, tier)
            HealthWidgetUi.text(views, R.id.weight_change, if (tier.mini) 11f else 12f, tier)
            HealthWidgetUi.frame(context, views, R.id.weight_root, R.id.weight_progress, tier)
            HealthWidgetUi.openApp(context, views, R.id.weight_root, OPEN_CODE)
            return views
        }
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
        val snapshot = snapshot(context)
        appWidgetManager.updateAppWidget(appWidgetId, HealthWidgetUi.views(newOptions) { build(context, it, snapshot) })
    }
}
