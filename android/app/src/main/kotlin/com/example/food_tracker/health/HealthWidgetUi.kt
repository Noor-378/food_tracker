package com.example.food_tracker.health

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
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

class WidgetTier(
    val width: Float,
    val height: Float,
    val mini: Boolean,
    val scale: Float,
    val status: Boolean = true,
)

object HealthWidgetUi {
    val TIERS = listOf(
        WidgetTier(90f, 40f, true, 0.85f),
        WidgetTier(170f, 40f, true, 1f),
        WidgetTier(90f, 85f, false, 0.8f, status = false),
        WidgetTier(90f, 115f, false, 0.9f),
        WidgetTier(140f, 100f, false, 0.95f),
        WidgetTier(140f, 140f, false, 1f),
        WidgetTier(220f, 150f, false, 1.1f),
        WidgetTier(250f, 200f, false, 1.25f),
        WidgetTier(300f, 260f, false, 1.45f),
    )

    fun views(options: Bundle?, build: (WidgetTier) -> RemoteViews): RemoteViews {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(TIERS.associate { SizeF(it.width, it.height) to build(it) })
        }
        val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        if (width <= 0 || height <= 0) return build(TIERS[5])
        return build(TIERS.lastOrNull { it.width <= width && it.height <= height } ?: TIERS.first())
    }

    fun rtl(context: Context, saved: Boolean?): Boolean =
        saved ?: (context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL)

    fun night(context: Context): Boolean =
        (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES

    fun accent(color: Int?, night: Boolean): Int? {
        color ?: return null
        if (!night) return color
        fun mix(a: Int) = (a + (255 - a) * 0.55f).toInt()
        return Color.rgb(mix(Color.red(color)), mix(Color.green(color)), mix(Color.blue(color)))
    }

    fun openApp(context: Context, views: RemoteViews, rootId: Int, requestCode: Int) {
        views.setOnClickPendingIntent(
            rootId,
            PendingIntent.getActivity(
                context,
                requestCode,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            ),
        )
    }

    fun text(views: RemoteViews, id: Int, sp: Float, tier: WidgetTier) =
        views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, sp * tier.scale)

    fun pad(context: Context, views: RemoteViews, rootId: Int, tier: WidgetTier) {
        val density = context.resources.displayMetrics.density
        val horizontal = ((if (tier.mini) 10f else 14f) * tier.scale * density).toInt()
        val vertical = ((if (tier.mini) 6f else 12f) * tier.scale * density).toInt()
        views.setViewPadding(rootId, horizontal, vertical, horizontal, vertical)
    }

    fun frame(context: Context, views: RemoteViews, rootId: Int, progressId: Int, tier: WidgetTier) {
        pad(context, views, rootId, tier)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setViewLayoutHeight(progressId, (if (tier.mini) 5f else 8f) * tier.scale, TypedValue.COMPLEX_UNIT_DIP)
        }
    }

    fun visible(show: Boolean) = if (show) View.VISIBLE else View.GONE
}
