package com.example.food_tracker.water

import android.content.Context
import android.content.SharedPreferences
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class WaterEntry(val id: Long, val at: Long, val amountMl: Int)

data class WaterConfig(
    val dayKey: Int,
    val totalMl: Int,
    val goalMl: Int,
    val amounts: List<Int>,
    val rtl: Boolean?,
    val color: Int?,
    val labels: Map<String, String>,
) {
    fun label(context: Context, key: String, fallback: Int): String = labels[key] ?: context.getString(fallback)
}

object WaterWidgetStore {
    private const val PREFS = "food_tracker_water_widget"
    private const val KEY_DAY = "day_key"
    private const val KEY_TOTAL = "total_ml"
    private const val KEY_GOAL = "goal_ml"
    private const val KEY_AMOUNTS = "amounts"
    private const val KEY_RTL = "rtl"
    private const val KEY_COLOR = "color"
    private const val KEY_LABELS = "labels"
    private const val KEY_PENDING = "pending"
    private const val KEY_LAST_ID = "last_id"
    const val DEFAULT_GOAL = 2000
    const val MAX_AMOUNT = 5000
    private const val MAX_PENDING = 200
    val DEFAULT_AMOUNTS = listOf(250, 500)

    private val lock = Any()

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun dayKey(time: Long = System.currentTimeMillis()): Int =
        SimpleDateFormat("yyyyMMdd", Locale.US).format(Date(time)).toInt()

    fun config(context: Context): WaterConfig {
        val store = prefs(context)
        val labels = mutableMapOf<String, String>()
        store.getString(KEY_LABELS, null)?.let { raw ->
            runCatching {
                val json = JSONObject(raw)
                json.keys().forEach { key -> labels[key] = json.getString(key) }
            }
        }
        val amounts = store.getString(KEY_AMOUNTS, null)
            ?.split(',')
            ?.mapNotNull { it.trim().toIntOrNull() }
            ?.filter { it in 1..MAX_AMOUNT }
            ?.takeIf { it.isNotEmpty() }
            ?: DEFAULT_AMOUNTS
        return WaterConfig(
            dayKey = store.getInt(KEY_DAY, 0),
            totalMl = store.getInt(KEY_TOTAL, 0),
            goalMl = store.getInt(KEY_GOAL, DEFAULT_GOAL).takeIf { it > 0 } ?: DEFAULT_GOAL,
            amounts = amounts,
            rtl = if (store.contains(KEY_RTL)) store.getBoolean(KEY_RTL, false) else null,
            color = if (store.contains(KEY_COLOR)) store.getInt(KEY_COLOR, 0) else null,
            labels = labels,
        )
    }

    fun todayMl(context: Context, config: WaterConfig = config(context)): Int {
        val today = dayKey()
        val base = if (config.dayKey == today) config.totalMl else 0
        return base + pending(context).filter { dayKey(it.at) == today }.sumOf { it.amountMl }
    }

    fun pending(context: Context): List<WaterEntry> {
        val raw = prefs(context).getString(KEY_PENDING, null) ?: return emptyList()
        return runCatching {
            val array = JSONArray(raw)
            (0 until array.length()).map { index ->
                val item = array.getJSONObject(index)
                WaterEntry(item.getLong("id"), item.getLong("at"), item.getInt("ml"))
            }
        }.getOrDefault(emptyList())
    }

    private fun writePending(store: SharedPreferences, entries: List<WaterEntry>, lastId: Long? = null) {
        val array = JSONArray()
        for (entry in entries) {
            array.put(JSONObject().put("id", entry.id).put("at", entry.at).put("ml", entry.amountMl))
        }
        store.edit().apply {
            putString(KEY_PENDING, array.toString())
            if (lastId != null) putLong(KEY_LAST_ID, lastId)
        }.apply()
    }

    fun add(context: Context, amountMl: Int): Boolean {
        if (amountMl !in 1..MAX_AMOUNT) return false
        synchronized(lock) {
            val store = prefs(context)
            val entries = pending(context)
            if (entries.size >= MAX_PENDING) return false
            val now = System.currentTimeMillis()
            val id = maxOf(now, store.getLong(KEY_LAST_ID, 0L) + 1)
            writePending(store, entries + WaterEntry(id, now, amountMl), id)
            return true
        }
    }

    fun sync(context: Context, values: Map<*, *>) {
        synchronized(lock) {
            val store = prefs(context)
            val consumed = (values["consumed"] as? List<*>)?.mapNotNull { (it as? Number)?.toLong() }?.toSet() ?: emptySet()
            val remaining = pending(context).filter { it.id !in consumed }
            val labels = JSONObject()
            (values["labels"] as? Map<*, *>)?.forEach { (key, value) ->
                if (key is String && value is String) labels.put(key, value)
            }
            store.edit().apply {
                (values["dayKey"] as? Number)?.let { putInt(KEY_DAY, it.toInt()) }
                (values["totalMl"] as? Number)?.let { putInt(KEY_TOTAL, it.toInt().coerceAtLeast(0)) }
                (values["goalMl"] as? Number)?.let { putInt(KEY_GOAL, it.toInt()) }
                (values["amounts"] as? List<*>)?.let { list ->
                    putString(KEY_AMOUNTS, list.mapNotNull { (it as? Number)?.toInt() }.joinToString(","))
                }
                (values["rtl"] as? Boolean)?.let { putBoolean(KEY_RTL, it) }
                (values["color"] as? Number)?.let { putInt(KEY_COLOR, it.toLong().toInt()) }
                putString(KEY_LABELS, labels.toString())
            }.apply()
            writePending(store, remaining)
        }
    }
}
