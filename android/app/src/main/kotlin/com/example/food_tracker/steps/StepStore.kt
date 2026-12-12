package com.example.food_tracker.steps

import android.Manifest
import android.content.Context
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.os.Build
import com.example.food_tracker.R
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class StepConfig(
    val enabled: Boolean,
    val notify: Boolean,
    val title: String,
    val body: String,
    val congratsTitle: String,
    val congratsBody: String,
    val goal: Int,
    val rtl: Boolean?,
    val color: Int?,
    val labels: Map<String, String>,
) {
    fun label(context: Context, key: String, fallback: Int): String = labels[key] ?: context.getString(fallback)
}

object StepStore {
    private const val PREFS = "food_tracker_steps"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_NOTIFY = "notify"
    private const val KEY_TITLE = "title"
    private const val KEY_BODY = "body"
    private const val KEY_CONGRATS_TITLE = "congrats_title"
    private const val KEY_CONGRATS_BODY = "congrats_body"
    private const val KEY_CONGRATS_DAY = "congrats_day"
    private const val KEY_GOAL = "goal"
    private const val KEY_RTL = "rtl"
    private const val KEY_COLOR = "color"
    private const val KEY_LABELS = "labels"
    private const val KEY_LAST_COUNTER = "last_counter"
    private const val KEY_DAYS = "days"
    private const val KEEP_DAYS = 120
    const val DEFAULT_GOAL = 8000

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun dayKey(now: Date = Date()): Int = SimpleDateFormat("yyyyMMdd", Locale.US).format(now).toInt()

    fun isSupported(context: Context): Boolean = sensor(context) != null

    fun sensor(context: Context): Sensor? =
        (context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager)?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)

    fun hasActivityPermission(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
            context.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) == PackageManager.PERMISSION_GRANTED

    fun hasNotificationPermission(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED

    fun canCount(context: Context): Boolean =
        config(context).enabled && isSupported(context) && hasActivityPermission(context)

    fun config(context: Context): StepConfig {
        val store = prefs(context)
        val labels = mutableMapOf<String, String>()
        store.getString(KEY_LABELS, null)?.let { raw ->
            runCatching {
                val json = JSONObject(raw)
                json.keys().forEach { key -> labels[key] = json.getString(key) }
            }
        }
        return StepConfig(
            enabled = store.getBoolean(KEY_ENABLED, false),
            notify = store.getBoolean(KEY_NOTIFY, false),
            title = store.getString(KEY_TITLE, null) ?: context.getString(R.string.steps_notification_title),
            body = store.getString(KEY_BODY, null) ?: context.getString(R.string.steps_notification_body),
            congratsTitle = store.getString(KEY_CONGRATS_TITLE, null) ?: context.getString(R.string.steps_congrats_title),
            congratsBody = store.getString(KEY_CONGRATS_BODY, null) ?: context.getString(R.string.steps_reached),
            goal = store.getInt(KEY_GOAL, DEFAULT_GOAL).takeIf { it > 0 } ?: DEFAULT_GOAL,
            rtl = if (store.contains(KEY_RTL)) store.getBoolean(KEY_RTL, false) else null,
            color = if (store.contains(KEY_COLOR)) store.getInt(KEY_COLOR, 0) else null,
            labels = labels,
        )
    }

    @Synchronized
    fun saveConfig(context: Context, values: Map<*, *>) {
        val wasEnabled = prefs(context).getBoolean(KEY_ENABLED, false)
        val enabled = values["enabled"] == true
        val editor = prefs(context).edit()
            .putBoolean(KEY_ENABLED, enabled)
            .putBoolean(KEY_NOTIFY, values["notify"] == true)
        (values["title"] as? String)?.let { editor.putString(KEY_TITLE, it) }
        (values["body"] as? String)?.let { editor.putString(KEY_BODY, it) }
        (values["congratsTitle"] as? String)?.let { editor.putString(KEY_CONGRATS_TITLE, it) }
        (values["congratsBody"] as? String)?.let { editor.putString(KEY_CONGRATS_BODY, it) }
        (values["goal"] as? Number)?.let { editor.putInt(KEY_GOAL, it.toInt()) }
        (values["rtl"] as? Boolean)?.let { editor.putBoolean(KEY_RTL, it) }
        (values["color"] as? Number)?.let { editor.putInt(KEY_COLOR, it.toLong().toInt()) }
        (values["labels"] as? Map<*, *>)?.let { map ->
            val json = JSONObject()
            map.forEach { (key, value) -> if (key is String && value is String) json.put(key, value) }
            editor.putString(KEY_LABELS, json.toString())
        }
        if (!enabled || !wasEnabled) editor.remove(KEY_LAST_COUNTER)
        editor.apply()
    }

    @Synchronized
    fun record(context: Context, counter: Long, now: Date = Date()): Int {
        val store = prefs(context)
        val today = dayKey(now)
        val days = readDays(store)
        val last = store.getLong(KEY_LAST_COUNTER, -1L)
        val delta = when {
            last < 0L -> 0L
            counter >= last -> counter - last
            else -> counter
        }
        val total = (days[today] ?: 0) + delta.toInt()
        days[today] = total
        val goal = store.getInt(KEY_GOAL, DEFAULT_GOAL).takeIf { it > 0 } ?: DEFAULT_GOAL
        val celebrate = total >= goal && store.getInt(KEY_CONGRATS_DAY, 0) != today
        val editor = store.edit()
            .putLong(KEY_LAST_COUNTER, counter)
            .putString(KEY_DAYS, writeDays(days))
        if (celebrate) editor.putInt(KEY_CONGRATS_DAY, today)
        editor.apply()
        if (celebrate) StepGoalNotifier.show(context, total)
        return total
    }

    @Synchronized
    fun today(context: Context, now: Date = Date()): Int = readDays(prefs(context))[dayKey(now)] ?: 0

    @Synchronized
    fun days(context: Context): Map<Int, Int> = readDays(prefs(context))

    private fun readDays(store: SharedPreferences): MutableMap<Int, Int> {
        val result = sortedMapOf<Int, Int>()
        val raw = store.getString(KEY_DAYS, null) ?: return result
        runCatching {
            val json = JSONObject(raw)
            json.keys().forEach { key -> key.toIntOrNull()?.let { result[it] = json.getInt(key) } }
        }
        return result
    }

    private fun writeDays(days: MutableMap<Int, Int>): String {
        val kept = days.keys.sorted().takeLast(KEEP_DAYS)
        val json = JSONObject()
        kept.forEach { json.put(it.toString(), days[it]) }
        return json.toString()
    }
}
