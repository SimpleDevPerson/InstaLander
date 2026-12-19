package com.simpledevperson.instalander

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat

internal object DriveUpdateNotification {
    private const val CHANNEL = "google_drive_updates"
    private const val ID = 4402

    fun cancel(context: Context) {
        context.getSystemService(NotificationManager::class.java).cancel(ID)
    }

    fun show(context: Context, imports: Int) {
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(context,
                Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        if (imports <= 0 || AppStateTransfer.isPaused(context) ||
            !NotificationManagerCompat.from(context).areNotificationsEnabled()) return
        val strings = AppLanguage.context(context)
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(NotificationChannel(CHANNEL,
            strings.getString(R.string.drive_update_channel), NotificationManager.IMPORTANCE_DEFAULT))
        val intent = context.packageManager.getLaunchIntentForPackage(context.packageName)
        val tap = intent?.let { PendingIntent.getActivity(context, ID, it,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE) }
        try {
            manager.notify(ID, NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_reminder)
                .setContentTitle(strings.getString(R.string.drive_update_title))
                .setContentText(strings.getString(R.string.drive_update_message))
                .setContentIntent(tap)
                .setOnlyAlertOnce(true)
                .setAutoCancel(true)
                .build())
        } catch (_: SecurityException) {
            // Permission may have been revoked since the import started.
        }
    }
}
