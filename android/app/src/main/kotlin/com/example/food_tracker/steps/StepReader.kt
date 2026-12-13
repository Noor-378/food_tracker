package com.example.food_tracker.steps

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import java.util.concurrent.atomic.AtomicBoolean

object StepReader {
    private const val TIMEOUT_MS = 2500L

    fun readOnce(context: Context, done: (Int?) -> Unit) {
        val app = context.applicationContext
        val manager = app.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        val sensor = StepStore.sensor(app)
        if (manager == null || sensor == null || !StepStore.canCount(app)) {
            done(null)
            return
        }
        val handler = Handler(Looper.getMainLooper())
        val finished = AtomicBoolean(false)
        lateinit var listener: SensorEventListener
        fun finish(value: Int?) {
            if (!finished.compareAndSet(false, true)) return
            manager.unregisterListener(listener)
            done(value)
        }
        listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                val steps = StepStore.record(app, event.values[0].toLong(), persist = true)
                finish(steps)
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
        }
        val registered = runCatching {
            manager.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_NORMAL, handler)
        }.getOrDefault(false)
        if (!registered) {
            finish(null)
            return
        }
        handler.postDelayed({ finish(null) }, TIMEOUT_MS)
    }
}
