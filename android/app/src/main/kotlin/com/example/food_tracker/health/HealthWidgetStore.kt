package com.example.food_tracker.health

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

class WidgetLabels(private val values: Map<String, String>) {
    fun get(context: Context, key: String, fallback: Int): String = values[key] ?: context.getString(fallback)

    fun opt(key: String): String? = values[key]
}

data class FastingData(
    val startMillis: Long?,
    val targetMinutes: Int,
    val rtl: Boolean?,
    val color: Int?,
    val labels: WidgetLabels,
) {
    val active: Boolean get() = startMillis != null && targetMinutes > 0

    val targetMillis: Long get() = targetMinutes * 60_000L
}

data class WeightData(
    val value: String?,
    val unit: String,
    val change: String?,
    val trend: String,
    val progress: Int?,
    val status: String?,
    val reached: Boolean,
    val rtl: Boolean?,
    val color: Int?,
    val labels: WidgetLabels,
)

data class StreakDay(
    val current: Int,
    val done: Boolean,
    val atRisk: Boolean,
    val dots: String,
    val weekdays: List<String>,
    val status: String,
)

data class StreakData(
    val dayKey: Int?,
    val longest: Int,
    val days: List<StreakDay>,
    val rtl: Boolean?,
    val color: Int?,
    val labels: WidgetLabels,
)

object HealthWidgetStore {
    private const val PREFS = "food_tracker_health_widgets"
    private const val KEY_FASTING = "fasting"
    private const val KEY_WEIGHT = "weight"
    private const val KEY_STREAK = "streak"

    private fun prefs(context: Context) =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    private fun read(context: Context, key: String): JSONObject =
        prefs(context).getString(key, null)?.let { runCatching { JSONObject(it) }.getOrNull() } ?: JSONObject()

    private fun write(context: Context, key: String, values: Map<*, *>) {
        val json = JSONObject()
        for ((name, value) in values) {
            if (name !is String || value == null) continue
            when (value) {
                is Map<*, *> -> {
                    val nested = JSONObject()
                    value.forEach { (k, v) -> if (k is String && v is String) nested.put(k, v) }
                    json.put(name, nested)
                }
                is Boolean, is String -> json.put(name, value)
                is Number -> json.put(name, value.toLong())
            }
        }
        prefs(context).edit().putString(key, json.toString()).apply()
    }

    fun saveFasting(context: Context, values: Map<*, *>) = write(context, KEY_FASTING, values)

    fun saveWeight(context: Context, values: Map<*, *>) = write(context, KEY_WEIGHT, values)

    fun saveStreak(context: Context, values: Map<*, *>) = write(context, KEY_STREAK, values)

    private fun JSONObject.longOrNull(key: String): Long? = if (has(key) && !isNull(key)) optLong(key) else null

    private fun JSONObject.stringOrNull(key: String): String? = if (has(key) && !isNull(key)) optString(key) else null

    private fun JSONObject.boolOrNull(key: String): Boolean? = if (has(key) && !isNull(key)) optBoolean(key) else null

    private fun JSONObject.labels(): WidgetLabels {
        val values = mutableMapOf<String, String>()
        optJSONObject("labels")?.let { json -> json.keys().forEach { key -> values[key] = json.optString(key) } }
        return WidgetLabels(values)
    }

    fun fasting(context: Context): FastingData {
        val json = read(context, KEY_FASTING)
        val active = json.optBoolean("active", false)
        return FastingData(
            startMillis = if (active) json.longOrNull("startMillis") else null,
            targetMinutes = json.optInt("targetMinutes", 0),
            rtl = json.boolOrNull("rtl"),
            color = json.longOrNull("color")?.toInt(),
            labels = json.labels(),
        )
    }

    fun weight(context: Context): WeightData {
        val json = read(context, KEY_WEIGHT)
        val hasData = json.optBoolean("hasData", false)
        return WeightData(
            value = if (hasData) json.stringOrNull("value") else null,
            unit = json.stringOrNull("unit") ?: "",
            change = json.stringOrNull("change"),
            trend = json.stringOrNull("trend") ?: "neutral",
            progress = json.longOrNull("progress")?.toInt()?.coerceIn(0, 100),
            status = json.stringOrNull("status"),
            reached = json.optBoolean("reached", false),
            rtl = json.boolOrNull("rtl"),
            color = json.longOrNull("color")?.toInt(),
            labels = json.labels(),
        )
    }

    fun streak(context: Context): StreakData {
        val json = read(context, KEY_STREAK)
        val days = runCatching { JSONArray(json.optString("days", "[]")) }.getOrNull() ?: JSONArray()
        return StreakData(
            dayKey = json.longOrNull("dayKey")?.toInt(),
            longest = json.optInt("longest", 0),
            days = (0 until days.length()).mapNotNull { index ->
                val day = days.optJSONObject(index) ?: return@mapNotNull null
                StreakDay(
                    current = day.optInt("current", 0),
                    done = day.optBoolean("done", false),
                    atRisk = day.optBoolean("atRisk", false),
                    dots = day.optString("dots", ""),
                    weekdays = day.optString("weekdays", "").split("|"),
                    status = day.optString("status", ""),
                )
            },
            rtl = json.boolOrNull("rtl"),
            color = json.longOrNull("color")?.toInt(),
            labels = json.labels(),
        )
    }
}
