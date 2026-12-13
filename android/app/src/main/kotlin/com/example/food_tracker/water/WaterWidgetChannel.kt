package com.example.food_tracker.water

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class WaterWidgetChannel(private val context: Context) : MethodChannel.MethodCallHandler {
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pending" -> result.success(
                WaterWidgetStore.pending(context).map { mapOf("id" to it.id, "at" to it.at, "ml" to it.amountMl) },
            )
            "sync" -> {
                val values = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
                WaterWidgetStore.sync(context, values)
                WaterWidgetProvider.refreshAll(context)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
