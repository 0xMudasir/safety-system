package com.fyp.safetysystem

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent

/**
 * The ongoing notification Android requires while [PowerButtonService] runs,
 * with the texts Dart sends in the user's language (FR-2, D-037). Tapping it
 * opens the app.
 */
object PowerButtonNotification {
    const val ID = 7001
    private const val CHANNEL_ID = "power_button_sos"

    fun build(context: Context, notice: PowerButtonNotice): Notification {
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(CHANNEL_ID, notice.channelName, NotificationManager.IMPORTANCE_LOW)
                .apply { description = notice.channelDescription },
        )
        val openApp = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE,
        )
        return Notification.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(notice.title)
            .setContentText(notice.text)
            .setStyle(Notification.BigTextStyle().bigText(notice.text))
            .setContentIntent(openApp)
            .setOngoing(true)
            .build()
    }

    /** Shows [notice] on the notification of the running service, for example in a new language. */
    fun update(context: Context, notice: PowerButtonNotice) {
        context.getSystemService(NotificationManager::class.java).notify(ID, build(context, notice))
    }
}
