package com.simpledevperson.instalander

import android.content.Context
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Only app-owned settings; Google credentials and SDK consent caches are excluded. */
internal object AppStateTransfer {
    private val fields = mapOf(
        "monthly_instagram_reminder" to mapOf("enabled" to "bool", "months" to "int", "day" to "int", "next" to "long"),
        "follower_tracking" to mapOf("username" to "string", "enabled" to "bool", "count" to "long", "lastCheck" to "long"),
        "drive_sync" to mapOf("enabled" to "bool", "background" to "bool", "interval" to "string", "email" to "string",
            "lastCheck" to "long", "status" to "string", "retryCount" to "int"),
        "debug_notifications" to mapOf("next" to "long"),
    )
    fun isPaused(context: Context): Boolean = context.getSharedPreferences("state_transfer", Context.MODE_PRIVATE)
        .getBoolean("paused", false)

    private fun capture(context: Context): Map<String, Map<String, Any?>> = fields.mapValues { (name, keys) ->
        context.getSharedPreferences(name, Context.MODE_PRIVATE).all.filterKeys { it in keys }
    }

    private fun pause(context: Context) {
        check(context.getSharedPreferences("state_transfer", Context.MODE_PRIVATE).edit().putBoolean("paused", true).commit())
        DriveSyncState.suspendForStateTransfer(context)
        FollowerTracking.setEnabled(context, false)
        MonthlyReminder.setEnabled(context, false)
        DebugNotifications.cancel(context)
        DriveUpdateNotification.cancel(context)
    }

    private fun restore(context: Context, values: Map<*, *>) {
        require(values.keys.all { it in fields })
        for ((name, keys) in fields) {
            val saved = values[name] as? Map<*, *> ?: emptyMap<Any, Any>()
            require(saved.keys.all { it in keys })
            for ((key, value) in saved) {
                require(when (keys[key]) {
                    "bool" -> value is Boolean
                    "string" -> value is String
                    "int" -> value is Number && value.toLong() in 0..Int.MAX_VALUE.toLong()
                    "long" -> value is Number && value.toLong() >= 0
                    else -> false
                })
            }
        }
        for ((name, keys) in fields) {
            val edit = context.getSharedPreferences(name, Context.MODE_PRIVATE).edit().clear()
            for ((key, value) in values[name] as? Map<*, *> ?: emptyMap<Any, Any>()) {
                when (keys[key]) {
                    "bool" -> edit.putBoolean(key as String, value as Boolean)
                    "string" -> edit.putString(key as String, value as String)
                    "int" -> edit.putInt(key as String, (value as Number).toInt())
                    "long" -> edit.putLong(key as String, (value as Number).toLong())
                }
            }
            check(edit.commit())
        }
        // Permissions and Google account access belong to the receiving device.
        if (!FollowerTracking.canNotify(context)) context.getSharedPreferences("follower_tracking", Context.MODE_PRIVATE)
            .edit().putBoolean("enabled", false).commit()
        if (!MonthlyReminder.canNotify(context)) context.getSharedPreferences("monthly_instagram_reminder", Context.MODE_PRIVATE)
            .edit().putBoolean("enabled", false).commit()
        val debug = context.getSharedPreferences("debug_notifications", Context.MODE_PRIVATE)
        if (debug.getLong("next", 0) <= System.currentTimeMillis()) debug.edit().remove("next").commit()
        check(context.getSharedPreferences("state_transfer", Context.MODE_PRIVATE).edit().clear().commit())
        MonthlyReminder.schedule(context)
        DebugNotifications.restore(context)
        FollowerTracking.restore(context)
        DriveSyncState.restore(context)
    }

    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "capture" -> result.success(capture(context))
                "pause" -> { pause(context); result.success(null) }
                "restore" -> { restore(context, call.arguments as Map<*, *>); result.success(null) }
                else -> result.notImplemented()
            }
        } catch (_: Exception) { result.error("state_transfer_failed", null, null) }
    }
}
