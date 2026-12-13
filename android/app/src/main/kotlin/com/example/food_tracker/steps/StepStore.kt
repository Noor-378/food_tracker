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
    private const val KEY_MANUAL_DAY = "manual_day"
    private const val KEY_MANUAL_STEPS = "manual_steps"
    private const val KEY_GOAL = "goal"
    private const val KEY_RTL = "rtl"
    private const val KEY_COLOR = "color"
    private const val KEY_LABELS = "labels"
    private const val KEY_LAST_COUNTER = "last_counter"
    private const val KEY_DAYS = "days"
    private const val KEEP_DAYS = 120
    const val DEFAULT_GOAL = 8000
    private const val PERSIST_INTERVAL_MS = 30_000L

    private var cachedConfig: StepConfig? = null
    private var cachedDays: MutableMap<Int, Int>? = null
    private var cachedCounter: Long? = null
    private var lastPersistAt = 0L
    private var lastPersistDay = 0
    private var dirty = false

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

    @Synchronized
    fun config(context: Context): StepConfig = cachedConfig ?: loadConfig(context).also { cachedConfig = it }

    private fun loadConfig(context: Context): StepConfig {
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
        (values["manualDay"] as? Number)?.let { editor.putInt(KEY_MANUAL_DAY, it.toInt()) }
        (values["manualSteps"] as? Number)?.let { editor.putInt(KEY_MANUAL_STEPS, it.toInt()) }
        (values["rtl"] as? Boolean)?.let { editor.putBoolean(KEY_RTL, it) }
        (values["color"] as? Number)?.let { editor.putInt(KEY_COLOR, it.toLong().toInt()) }
        (values["labels"] as? Map<*, *>)?.let { map ->
            val json = JSONObject()
            map.forEach { (key, value) -> if (key is String && value is String) json.put(key, value) }
            editor.putString(KEY_LABELS, json.toString())
        }
        if (!enabled || !wasEnabled) {
            editor.remove(KEY_LAST_COUNTER)
            cachedCounter = -1L
        }
        editor.apply()
        cachedConfig = null
        if (enabled) celebrateIfReached(context, dayKey(Date()))
    }

    @Synchronized
    fun record(context: Context, counter: Long, now: Date = Date(), persist: Boolean = false): Int {
        val store = prefs(context)
        val today = dayKey(now)
        val days = days(store)
        val last = cachedCounter ?: store.getLong(KEY_LAST_COUNTER, -1L)
        val delta = when {
            last < 0L -> 0L
            counter >= last -> counter - last
            else -> counter
        }
        cachedCounter = counter
        val device = (days[today] ?: 0) + delta.toInt()
        if (delta > 0L || days[today] == null) {
            days[today] = device
            dirty = true
        }
        val elapsed = android.os.SystemClock.elapsedRealtime() - lastPersistAt
        if (persist || today != lastPersistDay || elapsed >= PERSIST_INTERVAL_MS) flush(context, force = last != counter)
        if (delta > 0L) celebrateIfReached(context, today)
        return device
    }

    @Synchronized
    fun flush(context: Context, force: Boolean = false) {
        val counter = cachedCounter ?: return
        val days = cachedDays ?: return
        if (!dirty && !force) return
        prefs(context).edit()
            .putLong(KEY_LAST_COUNTER, counter)
            .putString(KEY_DAYS, writeDays(days))
            .apply()
        dirty = false
        lastPersistAt = android.os.SystemClock.elapsedRealtime()
        lastPersistDay = dayKey(Date())
    }

    private fun days(store: SharedPreferences): MutableMap<Int, Int> =
        cachedDays ?: readDays(store).also { cachedDays = it }

    private fun celebrateIfReached(context: Context, today: Int) {
        val store = prefs(context)
        val total = (days(store)[today] ?: 0) + manualFor(store, today)
        val goal = store.getInt(KEY_GOAL, DEFAULT_GOAL).takeIf { it > 0 } ?: DEFAULT_GOAL
        if (total < goal || store.getInt(KEY_CONGRATS_DAY, 0) == today) return
        store.edit().putInt(KEY_CONGRATS_DAY, today).apply()
        StepGoalNotifier.show(context, total)
    }

    private fun manualFor(store: SharedPreferences, day: Int): Int =
        if (store.getInt(KEY_MANUAL_DAY, 0) == day) store.getInt(KEY_MANUAL_STEPS, 0).coerceAtLeast(0) else 0

    @Synchronized
    fun deviceToday(context: Context, now: Date = Date()): Int = days(prefs(context))[dayKey(now)] ?: 0

    @Synchronized
    fun today(context: Context, now: Date = Date()): Int {
        val store = prefs(context)
        val day = dayKey(now)
        return (days(store)[day] ?: 0) + manualFor(store, day)
    }

    @Synchronized
    fun days(context: Context): Map<Int, Int> = HashMap(days(prefs(context)))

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
        if (days.size > KEEP_DAYS) days.keys.sorted().dropLast(KEEP_DAYS).forEach { days.remove(it) }
        val kept = days.keys.sorted()
        val json = JSONObject()
        kept.forEach { json.put(it.toString(), days[it]) }
        return json.toString()
    }
}
