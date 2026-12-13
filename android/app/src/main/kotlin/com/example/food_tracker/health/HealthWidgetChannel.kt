package com.example.food_tracker.health

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class HealthWidgetChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val values = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
        when (call.method) {
            "fasting" -> {
                HealthWidgetStore.saveFasting(context, values)
                FastingWidgetProvider.refreshAll(context)
                result.success(null)
            }
            "weight" -> {
                HealthWidgetStore.saveWeight(context, values)
                WeightWidgetProvider.refreshAll(context)
                result.success(null)
            }
            "streak" -> {
                HealthWidgetStore.saveStreak(context, values)
                StreakWidgetProvider.refreshAll(context)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
