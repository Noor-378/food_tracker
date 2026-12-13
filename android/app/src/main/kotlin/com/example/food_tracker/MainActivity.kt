package com.example.food_tracker

import android.Manifest
import android.os.Build
import com.example.food_tracker.health.HealthWidgetChannel
import com.example.food_tracker.steps.StepController
import com.example.food_tracker.steps.StepReader
import com.example.food_tracker.steps.StepStore
import com.example.food_tracker.steps.StepsLive
import com.example.food_tracker.water.WaterWidgetChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private companion object {
        const val STEPS_CHANNEL = "food_tracker/steps"
        const val STEPS_LIVE_CHANNEL = "food_tracker/steps/live"
        const val PERMISSION_REQUEST = 7301
        const val SOUNDS_CHANNEL = "food_tracker/sounds"
        const val WATER_WIDGET_CHANNEL = "food_tracker/water_widget"
        const val HEALTH_WIDGETS_CHANNEL = "food_tracker/health_widgets"
    }

    private var pendingPermission: MethodChannel.Result? = null
    private val sounds by lazy { ReminderSounds(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, STEPS_CHANNEL).setMethodCallHandler(::onStepsCall)
        EventChannel(messenger, STEPS_LIVE_CHANNEL).setStreamHandler(StepsLive(applicationContext))
        MethodChannel(messenger, SOUNDS_CHANNEL).setMethodCallHandler(sounds)
        MethodChannel(messenger, WATER_WIDGET_CHANNEL).setMethodCallHandler(WaterWidgetChannel(applicationContext))
        MethodChannel(messenger, HEALTH_WIDGETS_CHANNEL).setMethodCallHandler(HealthWidgetChannel(applicationContext))
    }

    override fun onDestroy() {
        sounds.stop()
        super.onDestroy()
    }

    private fun onStepsCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "status" -> result.success(StepController.status(this))
            "configure" -> {
                val values = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                StepStore.saveConfig(this, values)
                StepController.apply(this)
                result.success(StepController.status(this))
            }
            "requestPermissions" -> requestPermissions(call.argument<Boolean>("notifications") == true, result)
            "read" -> {
                val finish = {
                    result.success(mapOf("days" to StepStore.days(this).mapKeys { it.key.toString() }))
                }
                if (StepStore.canCount(this)) StepReader.readOnce(this) { finish() } else finish()
            }
            else -> result.notImplemented()
        }
    }

    private fun requestPermissions(notifications: Boolean, result: MethodChannel.Result) {
        val needed = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && !StepStore.hasActivityPermission(this)) {
            needed += Manifest.permission.ACTIVITY_RECOGNITION
        }
        if (notifications && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && !StepStore.hasNotificationPermission(this)) {
            needed += Manifest.permission.POST_NOTIFICATIONS
        }
        if (needed.isEmpty() || pendingPermission != null) {
            result.success(StepController.status(this))
            return
        }
        pendingPermission = result
        requestPermissions(needed.toTypedArray(), PERMISSION_REQUEST)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST) return
        val result = pendingPermission ?: return
        pendingPermission = null
        StepController.apply(this)
        result.success(StepController.status(this))
    }
}
