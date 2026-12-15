package com.simpledevperson.instalander

import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.Manifest
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

open class MainActivity : FlutterActivity() {
    private var driveSyncBridge: DriveSyncBridge? = null
    private val googleDrive by lazy { GoogleDriveAuthorization(this) }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!googleDrive.onActivityResult(requestCode, resultCode, data)) {
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun onDestroy() {
        driveSyncBridge?.dispose()
        driveSyncBridge = null
        googleDrive.dispose()
        super.onDestroy()
    }
    private var reminderResult: MethodChannel.Result? = null
    private var notificationAction: (() -> Boolean)? = null

    private fun withNotificationPermission(result: MethodChannel.Result, action: () -> Boolean) {
        if (reminderResult != null) {
            result.error("busy", AppLanguage.context(this).getString(R.string.notification_request_busy), null)
        } else if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            reminderResult = result
            notificationAction = action
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 4101)
        } else {
            result.success(action())
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 4101) {
            val allowed = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            reminderResult?.success(if (allowed) notificationAction?.invoke() ?: false else false)
            reminderResult = null
            notificationAction = null
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FollowerTracking.restore(this)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "com.simpledevperson.instalander/app_state")
            .setMethodCallHandler { call, result -> AppStateTransfer.handle(applicationContext, call, result) }
        driveSyncBridge = DriveSyncBridge(applicationContext, messenger)
        DriveSyncState.restore(this)
        MethodChannel(messenger, "com.simpledevperson.instalander/google_drive")
            .setMethodCallHandler(googleDrive::handle)
        MethodChannel(messenger, "com.simpledevperson.instalander/follower_tracking")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "state" -> result.success(FollowerTracking.state(this).toMap())
                    "setEnabled" -> if (call.arguments == true) {
                        withNotificationPermission(result) { FollowerTracking.setEnabled(this, true) }
                    } else {
                        result.success(FollowerTracking.setEnabled(this, false))
                    }
                    "setProfile" -> {
                        val name = (call.arguments as? String)?.let(InstagramFollowerCount::normalize)
                        if (name == null && call.arguments != null) {
                            result.error("invalid_username", null, null)
                        } else {
                            result.success(FollowerTracking.setProfile(this, name))
                        }
                    }
                    "clear" -> {
                        FollowerTracking.setEnabled(this, false)
                        FollowerTracking.setProfile(this, null)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(messenger, "com.simpledevperson.instalander/follower_count",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE, messenger.makeBackgroundTaskQueue())
            .setMethodCallHandler { call, result ->
                if (call.method == "load") {
                    val name = (call.arguments as? String)?.let(InstagramFollowerCount::normalize)
                    val count = name?.let { InstagramFollowerCount.Request().fetch(it) }
                    result.success(mapOf("count" to count?.count, "throttled" to (count?.throttled == true)))
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "com.simpledevperson.instalander/locale").setMethodCallHandler { call, result ->
            if (call.method == "setLanguage") {
                val language = call.arguments as? String
                if (language != null && language !in listOf("it", "en", "es")) {
                    result.error("invalid_language", "Unsupported language", null)
                } else {
                    AppLanguage.set(this, language)
                    result.success(null)
                }
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "com.simpledevperson.instalander/profiles").setMethodCallHandler { call, result ->
            if (call.method == "open") {
                val username = call.argument<String>("username")
                val inBrowser = call.argument<Boolean>("inBrowser") ?: false
                result.success(username != null && ProfileLauncher.open(this, username, inBrowser))
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "com.simpledevperson.instalander/file_metadata").setMethodCallHandler { call, result ->
            if (call.method == "creationDate") {
                val uri = call.arguments as? String
                result.success(uri?.let { FileCreationDate.read(this, it) })
            } else {
                result.notImplemented()
            }
        }
        MonthlyReminder.schedule(this)
        DebugNotifications.restore(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "com.simpledevperson.instalander/reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "showDebugNotification" -> withNotificationPermission(result) {
                    DebugNotifications.show(this)
                }
                "scheduleDebugNotification" -> {
                    val delay = (call.arguments as? Number)?.toLong()
                    if (delay == null || delay <= 0 || delay > Long.MAX_VALUE - System.currentTimeMillis()) {
                        result.error("invalid_delay", AppLanguage.context(this).getString(R.string.invalid_notification_delay), null)
                    } else {
                        withNotificationPermission(result) { DebugNotifications.schedule(this, delay) }
                    }
                }
                "cancelDebugNotification" -> {
                    DebugNotifications.cancel(this)
                    result.success(null)
                }
                "isEnabled" -> result.success(MonthlyReminder.isEnabled(this))
                "getIntervalMonths" -> result.success(MonthlyReminder.getIntervalMonths(this))
                "setIntervalMonths" -> {
                    val months = call.arguments as? Int
                    if (months !in listOf(1, 3, 6)) {
                        result.error("invalid_interval", AppLanguage.context(this).getString(R.string.invalid_reminder_interval), null)
                    } else {
                        MonthlyReminder.setIntervalMonths(this, months!!)
                        result.success(null)
                    }
                }
                "setEnabled" -> {
                    val enabled = call.arguments == true
                    if (enabled) {
                        withNotificationPermission(result) { MonthlyReminder.setEnabled(this, true) }
                    } else {
                        result.success(MonthlyReminder.setEnabled(this, false))
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.simpledevperson.instalander/app_icon",
        ).setMethodCallHandler { call, result ->
            if (call.method != "setAppIcon") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val selectedAlias = when (call.arguments) {
                "original" -> "OriginalIconAlias"
                "dark" -> "DarkIconAlias"
                "white" -> "WhiteIconAlias"
                "glowDark" -> "GlowDarkIconAlias"
                else -> {
                    result.error("invalid_icon", "Unknown app icon option", null)
                    return@setMethodCallHandler
                }
            }
            try {
                val aliases = listOf(selectedAlias) + listOf(
                    "OriginalIconAlias", "DarkIconAlias", "WhiteIconAlias", "GlowDarkIconAlias",
                ).filter { it != selectedAlias }
                val changes = aliases.mapNotNull { alias ->
                    val component = ComponentName(this, "$packageName.$alias")
                    val enabled = alias == selectedAlias
                    val current = packageManager.getComponentEnabledSetting(component)
                    val wasEnabled = when (current) {
                        PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> alias == "WhiteIconAlias"
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
                        else -> false
                    }
                    if (enabled == wasEnabled) null else component to if (enabled)
                        PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    else PackageManager.COMPONENT_ENABLED_STATE_DISABLED
                }
                // Avoid refreshing the launcher on every app start. On Android
                // 13+, publish both alias changes together so it sees one icon.
                if (Build.VERSION.SDK_INT >= 33) {
                    if (changes.isNotEmpty()) packageManager.setComponentEnabledSettings(changes.map { (component, state) ->
                        PackageManager.ComponentEnabledSetting(component, state, PackageManager.DONT_KILL_APP)
                    })
                } else {
                    // Enable the replacement before disabling the previous icon.
                    for ((component, state) in changes) packageManager.setComponentEnabledSetting(
                        component, state, PackageManager.DONT_KILL_APP,
                    )
                }
                result.success(null)
            } catch (_: Exception) {
                result.error("icon_update_failed", "Unable to update launcher icon", null)
            }
        }
    }
}
