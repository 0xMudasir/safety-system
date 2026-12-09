package com.fyp.safetysystem

import android.app.Notification
import android.app.NotificationManager
import android.content.Context

/**
 * The ongoing notification Android requires while [PowerButtonService] runs,
 * with the texts Dart sends in the user's language (FR-2, D-037). Tapping it
 * opens the app.
 */
object PowerButtonNotification {
    const val ID = 7001
    private const val CHANNEL_ID = "power_button_sos"

    fun build(context: Context, notice: OngoingNotice): Notification =
        notice.notification(context, CHANNEL_ID, NotificationManager.IMPORTANCE_LOW)

    /** Shows [notice] on the notification of the running service, for example in a new language. */
    fun update(context: Context, notice: OngoingNotice) {
        context.getSystemService(NotificationManager::class.java).notify(ID, build(context, notice))
    }
}
