package com.example.food_tracker.steps

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

class StepsLive(private val context: Context) : EventChannel.StreamHandler, SensorEventListener {

    companion object {
        private val main = Handler(Looper.getMainLooper())
        private var sink: EventChannel.EventSink? = null

        fun emit(steps: Int) {
            main.post { sink?.success(steps) }
        }
    }

    private var listening = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        events.success(StepStore.today(context))
        start()
    }

    override fun onCancel(arguments: Any?) {
        stop()
        sink = null
    }

    private fun start() {
        if (listening || !StepStore.canCount(context)) return
        val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
        val sensor = StepStore.sensor(context) ?: return
        listening = runCatching { manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI) }.getOrDefault(false)
    }

    private fun stop() {
        if (!listening) return
        (context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager)?.unregisterListener(this)
        listening = false
    }

    override fun onSensorChanged(event: SensorEvent) {
        val steps = StepStore.record(context, event.values[0].toLong())
        emit(steps)
        StepCounterService.refresh(context)
        StepsWidgetProvider.refreshAll(context)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
