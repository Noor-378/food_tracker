package com.example.food_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class NutritionWidgetProvider : HomeWidgetProvider() {

    private enum class Kind(
        val ltr: Int,
        val rtl: Int,
        val title: Float,
        val label: Float,
        val value: Float,
        val unit: Float,
        val note: Float,
        val macroLabel: Float,
        val macroValue: Float,
        val footer: Float,
        val padH: Float,
        val padV: Float,
        val bar: Float,
        val macroBar: Float,
    ) {
        MINI(R.layout.nutrition_widget_mini_ltr, R.layout.nutrition_widget_mini_rtl, 7f, 7f, 9f, 7f, 7f, 7f, 7f, 7f, 8f, 3f, 2f, 1f),
        DENSE(R.layout.nutrition_widget_dense_ltr, R.layout.nutrition_widget_dense_rtl, 10f, 9f, 16f, 10f, 9f, 9f, 9f, 9f, 10f, 6f, 4f, 2f),
        FULL(R.layout.nutrition_widget_ltr, R.layout.nutrition_widget_rtl, 14f, 12f, 28f, 13f, 12f, 11f, 12f, 11f, 16f, 14f, 8f, 5f),
    }

    private class Tier(val width: Float, val height: Float, val kind: Kind, val scale: Float, val spread: Float = 1f)

    private companion object {
        val TIERS = listOf(
            Tier(90f, 40f, Kind.MINI, 1f),
            Tier(90f, 56f, Kind.MINI, 1.3f),
            Tier(90f, 80f, Kind.DENSE, 0.9f),
            Tier(90f, 105f, Kind.DENSE, 1f),
            Tier(90f, 135f, Kind.DENSE, 1.25f),
            Tier(90f, 170f, Kind.DENSE, 1.35f, 2.1f),
            Tier(90f, 200f, Kind.DENSE, 1.45f, 2.6f),
            Tier(220f, 170f, Kind.FULL, 1f),
            Tier(220f, 230f, Kind.FULL, 1.2f),
            Tier(220f, 300f, Kind.FULL, 1.45f),
        )
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (appWidgetId in appWidgetIds) {
            appWidgetManager.updateAppWidget(
                appWidgetId,
                viewsFor(context, appWidgetManager.getAppWidgetOptions(appWidgetId), widgetData),
            )
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        appWidgetManager.updateAppWidget(appWidgetId, viewsFor(context, newOptions, HomeWidgetPlugin.getData(context)))
    }

    private fun viewsFor(context: Context, options: Bundle?, data: SharedPreferences): RemoteViews {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return RemoteViews(TIERS.associate { SizeF(it.width, it.height) to buildViews(context, data, it) })
        }
        val width = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) ?: 0
        val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT) ?: 0
        if (width <= 0 || height <= 0) return buildViews(context, data, TIERS[5])
        val tier = TIERS.lastOrNull { it.width <= width && it.height <= height } ?: TIERS.first()
        return buildViews(context, data, tier)
    }

    private fun buildViews(context: Context, data: SharedPreferences, tier: Tier): RemoteViews {
        val kind = tier.kind
        val dense = kind != Kind.FULL
        val rtl = data.getString("rtl", null)?.let { it == "true" }
            ?: (context.resources.configuration.layoutDirection == View.LAYOUT_DIRECTION_RTL)
        val layout = if (rtl) kind.rtl else kind.ltr
        val views = RemoteViews(context.packageName, layout)
        val now = Date()
        val fresh = data.getString("day_key", null) == SimpleDateFormat("yyyyMMdd", Locale.US).format(now)
        val empty = data.getString("empty", null) ?: context.getString(R.string.widget_empty)
        val onSurface = context.getColor(R.color.widget_on_surface)
        val warning = context.getColor(R.color.widget_warning)

        views.setTextViewText(R.id.widget_title, titleFor(context, data))
        accentFor(context, data)?.let { views.setTextColor(R.id.widget_title, it) }

        views.setTextViewText(R.id.calories_label, text(data, "calories_label", context.getString(R.string.widget_calories)))
        views.setTextViewText(R.id.calories_value, if (fresh) text(data, "calories_value", empty) else empty)
        views.setTextViewText(R.id.calories_unit, text(data, "calories_unit", context.getString(R.string.widget_kcal)))
        views.setProgressBar(R.id.calories_progress, 100, if (fresh) percent(data, "calories_progress") else 0, false)
        views.setTextColor(R.id.calories_value, if (fresh && flag(data, "calories_over")) warning else onSurface)

        bindMacro(views, data, fresh, empty, onSurface, warning, "protein", R.id.protein_label, R.id.protein_value, R.id.protein_progress)
        bindMacro(views, data, fresh, empty, onSurface, warning, "carbs", R.id.carbs_label, R.id.carbs_value, R.id.carbs_progress)
        bindMacro(views, data, fresh, empty, onSurface, warning, "fat", R.id.fat_label, R.id.fat_value, R.id.fat_progress)

        val note = if (fresh) text(data, "calories_note", "") else text(data, "stale_note", context.getString(R.string.widget_open_app))
        val incomplete = if (fresh) text(data, "incomplete_note", "") else ""
        if (dense) {
            views.setTextViewText(R.id.calories_note, listOf(note, incomplete).filter { it.isNotEmpty() }.joinToString(" · "))
            views.setViewVisibility(R.id.widget_footer, View.GONE)
        } else {
            views.setTextViewText(R.id.calories_note, note)
            views.setTextViewText(R.id.widget_footer, incomplete)
            views.setViewVisibility(R.id.widget_footer, if (incomplete.isEmpty()) View.GONE else View.VISIBLE)
        }

        scale(context, views, kind, tier.scale)
        spreadDense(views, tier)
        views.setOnClickPendingIntent(R.id.widget_root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java))
        return views
    }

    private fun scale(context: Context, views: RemoteViews, kind: Kind, factor: Float) {
        fun size(id: Int, base: Float) = views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, base * factor)
        size(R.id.widget_title, kind.title)
        size(R.id.calories_label, kind.label)
        size(R.id.calories_value, kind.value)
        size(R.id.calories_unit, kind.unit)
        size(R.id.calories_note, kind.note)
        size(R.id.widget_footer, kind.footer)
        for (id in intArrayOf(R.id.protein_label, R.id.carbs_label, R.id.fat_label)) size(id, kind.macroLabel)
        for (id in intArrayOf(R.id.protein_value, R.id.carbs_value, R.id.fat_value)) size(id, kind.macroValue)
        val density = context.resources.displayMetrics.density
        val horizontal = (kind.padH * factor * density).toInt()
        val vertical = (kind.padV * factor * density).toInt()
        views.setViewPadding(R.id.widget_root, horizontal, vertical, horizontal, vertical)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setViewLayoutHeight(R.id.calories_progress, kind.bar * factor, TypedValue.COMPLEX_UNIT_DIP)
            for (id in intArrayOf(R.id.protein_progress, R.id.carbs_progress, R.id.fat_progress)) {
                views.setViewLayoutHeight(id, kind.macroBar * factor, TypedValue.COMPLEX_UNIT_DIP)
            }
        }
    }

    private fun spreadDense(views: RemoteViews, tier: Tier) {
        if (tier.spread == 1f || tier.kind != Kind.DENSE || Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        val s = tier.spread
        fun top(id: Int, base: Float) =
            views.setViewLayoutMargin(id, RemoteViews.MARGIN_TOP, base * s, TypedValue.COMPLEX_UNIT_DIP)
        views.setViewLayoutHeight(R.id.calories_progress, tier.kind.bar * tier.scale * s, TypedValue.COMPLEX_UNIT_DIP)
        top(R.id.calories_progress, 2f)
        top(R.id.calories_note, 1f)
        top(R.id.macros_row, 3f)
        top(R.id.carbs_row, 2f)
        top(R.id.fat_row, 2f)
        for (id in intArrayOf(R.id.protein_progress, R.id.carbs_progress, R.id.fat_progress)) {
            views.setViewLayoutHeight(id, tier.kind.macroBar * tier.scale * s, TypedValue.COMPLEX_UNIT_DIP)
            top(id, 1f)
        }
    }

    private fun bindMacro(
        views: RemoteViews,
        data: SharedPreferences,
        fresh: Boolean,
        empty: String,
        onSurface: Int,
        warning: Int,
        name: String,
        labelId: Int,
        valueId: Int,
        progressId: Int,
    ) {
        data.getString("${name}_label", null)?.let { views.setTextViewText(labelId, it) }
        views.setTextViewText(valueId, if (fresh) text(data, "${name}_value", empty) else empty)
        views.setTextColor(valueId, if (fresh && flag(data, "${name}_over")) warning else onSurface)
        views.setProgressBar(progressId, 100, if (fresh) percent(data, "${name}_progress") else 0, false)
    }

    private fun titleFor(context: Context, data: SharedPreferences): String =
        text(data, "today_label", context.getString(R.string.widget_today))

    private fun accentFor(context: Context, data: SharedPreferences): Int? {
        val color = data.getString("main_color", null)?.toLongOrNull()?.toInt() ?: return null
        val night = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        return if (night) blend(color, Color.WHITE, 0.55f) else color
    }

    private fun blend(from: Int, to: Int, amount: Float): Int {
        fun mix(a: Int, b: Int) = (a + (b - a) * amount).toInt()
        return Color.rgb(
            mix(Color.red(from), Color.red(to)),
            mix(Color.green(from), Color.green(to)),
            mix(Color.blue(from), Color.blue(to)),
        )
    }

    private fun text(data: SharedPreferences, key: String, fallback: String): String =
        data.getString(key, null) ?: fallback

    private fun flag(data: SharedPreferences, key: String): Boolean = data.getString(key, null) == "true"

    private fun percent(data: SharedPreferences, key: String): Int =
        (data.getString(key, null)?.toIntOrNull() ?: 0).coerceIn(0, 100)
}
