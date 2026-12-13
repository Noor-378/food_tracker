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
        private var active: StepsLive? = null

        fun resumeIfListening() {
            main.post { if (sink != null) active?.start() }
        }

        fun emit(steps: Int) {
            if (sink == null) return
            main.post { sink?.success(steps) }
        }
    }

    private var listening = false

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        active = this
        events.success(StepStore.deviceToday(context))
        start()
    }

    override fun onCancel(arguments: Any?) {
        stop()
        sink = null
        if (active === this) active = null
    }

    private fun start() {
        if (listening || StepCounterService.isRunning || !StepStore.canCount(context)) return
        val manager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager ?: return
        val sensor = StepStore.sensor(context) ?: return
        listening = runCatching { manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_UI) }.getOrDefault(false)
    }

    private fun stop() {
        if (!listening) return
        (context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager)?.unregisterListener(this)
        listening = false
        StepStore.flush(context)
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (StepCounterService.isRunning) {
            stop()
            return
        }
        val steps = StepStore.record(context, event.values[0].toLong())
        emit(steps)
        StepUi.requestWidgets(context)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
