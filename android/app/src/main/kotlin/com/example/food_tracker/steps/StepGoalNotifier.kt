package com.example.food_tracker.steps

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import com.example.food_tracker.MainActivity
import com.example.food_tracker.R

object StepGoalNotifier {
    private const val CHANNEL_ID = "steps_goal"
    private const val NOTIFICATION_ID = 4712

    fun show(context: Context, steps: Int) {
        val app = context.applicationContext
        if (!StepStore.hasNotificationPermission(app)) return
        val manager = app.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, app.getString(R.string.steps_goal_channel_name), NotificationManager.IMPORTANCE_DEFAULT)
                    .apply { description = app.getString(R.string.steps_goal_channel_description) },
            )
        }
        val config = StepStore.config(app)
        val open = PendingIntent.getActivity(
            app,
            2,
            Intent(app, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(app, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(app).setPriority(Notification.PRIORITY_DEFAULT)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_steps)
            .setContentTitle(config.congratsTitle)
            .setContentText(config.congratsBody)
            .setStyle(Notification.BigTextStyle().bigText(config.congratsBody))
            .setAutoCancel(true)
            .setContentIntent(open)
        config.color?.let { builder.setColor(it) }
        runCatching { manager.notify(NOTIFICATION_ID, builder.build()) }
    }
}
