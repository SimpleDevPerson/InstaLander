package com.simpledevperson.instalander

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.UUID
import java.util.concurrent.TimeUnit

/** A deferrable job, with no foreground service, alarms or permanent process. */
class DriveSyncJob : JobService() {
    private var engine: FlutterEngine? = null
    private var bridge: DriveSyncBridge? = null
    private var authorization: GoogleDriveAuthorization? = null
    private var parameters: JobParameters? = null
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { finish(false) }

    override fun onStartJob(params: JobParameters): Boolean {
        if (!DriveSyncState.backgroundEnabled(this)) return false
        if (engine != null) return false
        parameters = params
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(applicationContext)
            loader.ensureInitializationComplete(applicationContext, null)
            val worker = FlutterEngine(applicationContext)
            engine = worker
            authorization = GoogleDriveAuthorization(applicationContext)
            MethodChannel(worker.dartExecutor.binaryMessenger, "com.simpledevperson.instalander/google_drive")
                .setMethodCallHandler(authorization!!::handle)
            bridge = DriveSyncBridge(applicationContext, worker.dartExecutor.binaryMessenger) { pending ->
                // Deliver the method result before disposing its engine.
                handler.post { finish(pending) }
            }
            worker.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "driveSyncMain"),
            )
            handler.postDelayed(timeout, TimeUnit.MINUTES.toMillis(4))
        } catch (_: Exception) {
            handler.post { finish(false) }
        }
        return true
    }

    private fun finish(pending: Boolean) {
        val params = parameters ?: return
        parameters = null
        disposeEngine()
        jobFinished(params, false)
        DriveSyncState.scheduleNext(this, pending)
    }

    private fun disposeEngine() {
        handler.removeCallbacks(timeout)
        authorization?.dispose()
        authorization = null
        bridge?.dispose()
        bridge = null
        engine?.destroy()
        engine = null
    }

    override fun onStopJob(params: JobParameters): Boolean {
        parameters = null
        disposeEngine()
        return DriveSyncState.backgroundEnabled(this)
    }

    override fun onDestroy() {
        disposeEngine()
        super.onDestroy()
    }
}

internal object DriveSyncState {
    const val JOB = 4401
    private fun prefs(context: Context) = context.getSharedPreferences("drive_sync", Context.MODE_PRIVATE)
    private var claimOwner: Any? = null
    private var claimToken: String? = null
    private var revision = 0L

    fun backgroundEnabled(context: Context): Boolean = prefs(context).let {
        !AppStateTransfer.isPaused(context) && it.getBoolean("enabled", false) && it.getBoolean("background", false) && it.getString("email", null) != null
    }

    fun state(context: Context): Map<String, Any?> = prefs(context).let {
        mapOf("enabled" to it.getBoolean("enabled", false),
            "background" to it.getBoolean("background", false),
            "interval" to (it.getString("interval", "day") ?: "day"),
            "email" to it.getString("email", null),
            "lastCheck" to it.getLong("lastCheck", 0),
            "status" to (it.getString("status", "idle") ?: "idle"))
    }

    fun configure(context: Context, enabled: Boolean, background: Boolean, interval: String, email: String?) {
        require(interval in listOf("day", "week", "month"))
        require(!enabled || !email.isNullOrBlank())
        val previous = state(context)
        check(prefs(context).edit().putBoolean("enabled", enabled).putBoolean("background", background)
            .putString("interval", interval).putString("email", email).remove("retryCount").commit())
        revision++
        if (!backgroundEnabled(context)) {
            context.getSystemService(JobScheduler::class.java).cancel(JOB)
        } else if (previous["background"] != background || previous["enabled"] != enabled || previous["interval"] != interval || previous["email"] != email) {
            if (!scheduleNext(context, false)) {
                prefs(context).edit().putBoolean("background", false).commit()
                throw IllegalStateException("Unable to schedule Drive job")
            }
        } else restore(context)
    }

    fun suspendForStateTransfer(context: Context) {
        revision++
        context.getSystemService(JobScheduler::class.java).cancel(JOB)
    }

    fun clear(context: Context) {
        revision++
        DriveUpdateNotification.cancel(context)
        prefs(context).edit().clear().commit()
        context.getSystemService(JobScheduler::class.java).cancel(JOB)
    }

    fun restore(context: Context) {
        if (backgroundEnabled(context) && context.getSystemService(JobScheduler::class.java).getPendingJob(JOB) == null) {
            scheduleNext(context, false)
        }
    }

    fun scheduleNext(context: Context, pending: Boolean): Boolean {
        if (!backgroundEnabled(context)) return true
        val saved = prefs(context)
        val retries = if (pending) saved.getInt("retryCount", 0) else 0
        // A newly discovered export gets at most two short stability rechecks.
        val soon = pending && retries < 2
        saved.edit().putInt("retryCount", if (soon) retries + 1 else 0).apply()
        val next = Calendar.getInstance().apply {
            if (soon) add(Calendar.MINUTE, 30)
            else when (saved.getString("interval", "day")) {
                "week" -> add(Calendar.DAY_OF_YEAR, 7)
                "month" -> add(Calendar.MONTH, 1)
                else -> add(Calendar.DAY_OF_YEAR, 1)
            }
        }.timeInMillis
        val job = JobInfo.Builder(JOB, ComponentName(context, DriveSyncJob::class.java))
            .setPersisted(true).setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
            .setRequiresBatteryNotLow(true)
            .setMinimumLatency((next - System.currentTimeMillis()).coerceAtLeast(0))
            .setBackoffCriteria(TimeUnit.MINUTES.toMillis(30), JobInfo.BACKOFF_POLICY_EXPONENTIAL)
            .build()
        return context.getSystemService(JobScheduler::class.java).schedule(job) == JobScheduler.RESULT_SUCCESS
    }

    fun claim(context: Context, owner: Any, background: Boolean): String? {
        val state = state(context)
        if (AppStateTransfer.isPaused(context) || claimOwner != null || state["enabled"] != true || (background && state["background"] != true)) return null
        claimOwner = owner
        claimToken = "${revision}:${UUID.randomUUID()}"
        return claimToken
    }

    fun valid(context: Context, owner: Any, token: String?, email: String?): Boolean =
        !AppStateTransfer.isPaused(context) && claimOwner === owner && claimToken == token && token?.startsWith("${revision}:") == true &&
            state(context)["enabled"] == true && state(context)["email"] == email

    fun release(owner: Any) {
        if (claimOwner === owner) { claimOwner = null; claimToken = null }
    }

    fun record(context: Context, status: String) {
        if (AppStateTransfer.isPaused(context)) return
        prefs(context).edit().putLong("lastCheck", System.currentTimeMillis()).putString("status", status).apply()
    }
}

/** Serializes history mutations across the UI and the short-lived worker engine. */
private object DriveHistoryLock {
    private var owner: Any? = null
    private val waiting = ArrayDeque<Pair<Any, MethodChannel.Result>>()
    fun acquire(session: Any, result: MethodChannel.Result) {
        if (owner == null) { owner = session; result.success(null) }
        else waiting.addLast(session to result)
    }
    fun release(session: Any) {
        if (owner !== session) return
        owner = null
        if (waiting.isNotEmpty()) {
            val (next, result) = waiting.removeFirst()
            owner = next
            result.success(null)
        }
    }
    fun dispose(session: Any) {
        waiting.removeAll { it.first === session }
        release(session)
    }
}

internal class DriveSyncBridge(
    private val context: Context,
    messenger: BinaryMessenger,
    private val finished: ((Boolean) -> Unit)? = null,
) {
    private val sync = MethodChannel(messenger, "com.simpledevperson.instalander/drive_sync")
    private val lock = MethodChannel(messenger, "com.simpledevperson.instalander/history_lock")
    companion object { private val foreground = mutableSetOf<MethodChannel>() }
    init {
        if (finished == null) foreground.add(sync)
        lock.setMethodCallHandler { call, result ->
            when (call.method) {
                "acquire" -> DriveHistoryLock.acquire(this, result)
                "release" -> { DriveHistoryLock.release(this); result.success(null) }
                else -> result.notImplemented()
            }
        }
        sync.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "state" -> result.success(DriveSyncState.state(context))
                    "configure" -> {
                        DriveSyncState.configure(context, call.argument<Boolean>("enabled") == true,
                            call.argument<Boolean>("background") == true, call.argument<String>("interval") ?: "day",
                            call.argument<String>("email"))
                        result.success(DriveSyncState.state(context))
                    }
                    "clear" -> { DriveSyncState.clear(context); result.success(null) }
                    "notifyUpdated" -> {
                        DriveUpdateNotification.show(context, (call.arguments as? Number)?.toInt() ?: 0)
                        result.success(null)
                    }
                    "claim" -> result.success(DriveSyncState.claim(context, this, call.arguments == true))
                    "valid" -> result.success(DriveSyncState.valid(context, this, call.argument<String>("token"), call.argument<String>("email")))
                    "release" -> { DriveSyncState.release(this); result.success(null) }
                    "record" -> {
                        val status = call.arguments as? String ?: "error"
                        DriveSyncState.record(context, status)
                        if (finished == null && status == "pending") DriveSyncState.scheduleNext(context, true)
                        result.success(null)
                        if (status != "unchanged") foreground.toList().forEach { it.invokeMethod("changed", null) }
                    }
                    "finished" -> { result.success(null); finished?.invoke(call.arguments == true) }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) { result.error("drive_sync_failed", null, null) }
        }
    }
    fun dispose() {
        foreground.remove(sync)
        DriveSyncState.release(this)
        DriveHistoryLock.dispose(this)
        sync.setMethodCallHandler(null)
        lock.setMethodCallHandler(null)
    }
}
