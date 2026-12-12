package com.example.food_tracker.steps

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.IBinder
import com.example.food_tracker.MainActivity
import com.example.food_tracker.R
import java.text.NumberFormat
import java.util.Locale

class StepCounterService : Service(), SensorEventListener {

    companion object {
        private const val CHANNEL_ID = "steps_live"
        private const val NOTIFICATION_ID = 4711

        @Volatile
        private var instance: StepCounterService? = null

        val isRunning: Boolean get() = instance != null

        fun refresh(context: Context) {
            instance?.render()
        }
    }

    private var lastShown = -1
    private var lastConfigHash = 0

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
        createChannel()
        val started = runCatching {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(NOTIFICATION_ID, build(StepStore.today(this)), ServiceInfo.FOREGROUND_SERVICE_TYPE_HEALTH)
            } else {
                startForeground(NOTIFICATION_ID, build(StepStore.today(this)))
            }
        }.isSuccess
        if (!started || !StepStore.canCount(this)) {
            stopSelf()
            return
        }
        val manager = getSystemService(Context.SENSOR_SERVICE) as? SensorManager
        val sensor = StepStore.sensor(this)
        if (manager == null || sensor == null) {
            stopSelf()
            return
        }
        manager.registerListener(this, sensor, SensorManager.SENSOR_DELAY_NORMAL)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val config = StepStore.config(this)
        if (!config.enabled || !config.notify || !StepStore.canCount(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        render()
        return START_STICKY
    }

    override fun onDestroy() {
        (getSystemService(Context.SENSOR_SERVICE) as? SensorManager)?.unregisterListener(this)
        instance = null
        super.onDestroy()
    }

    override fun onSensorChanged(event: SensorEvent) {
        val steps = StepStore.record(this, event.values[0].toLong())
        render(steps)
        StepsLive.emit(steps)
        StepsWidgetProvider.refreshAll(this)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private fun render(steps: Int = StepStore.today(this)) {
        val config = StepStore.config(this)
        val hash = config.hashCode()
        if (steps == lastShown && hash == lastConfigHash) return
        lastShown = steps
        lastConfigHash = hash
        (getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager)?.notify(NOTIFICATION_ID, build(steps))
    }

    private fun build(steps: Int): Notification {
        val config = StepStore.config(this)
        val format = NumberFormat.getIntegerInstance(Locale.getDefault())
        val unit = config.label(this, "unit", R.string.steps_unit)
        val counter = "${format.format(steps)} / ${format.format(config.goal)} $unit"
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_LOW)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_steps)
            .setContentTitle(config.title)
            .setContentText(counter)
            .setSubText(config.body)
            .setStyle(Notification.BigTextStyle().bigText("$counter\n${config.body}"))
            .setProgress(config.goal, steps.coerceAtMost(config.goal), false)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setContentIntent(open)
        config.color?.let { builder.setColor(it) }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return builder.build()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        val channel = NotificationChannel(CHANNEL_ID, getString(R.string.steps_channel_name), NotificationManager.IMPORTANCE_LOW).apply {
            description = getString(R.string.steps_channel_description)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }
}
