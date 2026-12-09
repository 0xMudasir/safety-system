package com.fyp.safetysystem

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import io.flutter.plugin.common.MethodCall

/**
 * What the ongoing notification of one of the app's foreground services
 * says, in the user's language: Dart sends it, as the platform code has no
 * texts of its own. [PowerButtonService] (D-037) and [LocationService]
 * (D-043) each show one. The Dart side is `OngoingNotice`.
 */
data class OngoingNotice(
    val title: String,
    val text: String,
    val channelName: String,
    val channelDescription: String,
) {
    /** Keeps it with [editor], so a service can show it before Dart runs. */
    fun writeTo(editor: SharedPreferences.Editor): SharedPreferences.Editor = editor
        .putString(KEY_TITLE, title)
        .putString(KEY_TEXT, text)
        .putString(KEY_CHANNEL_NAME, channelName)
        .putString(KEY_CHANNEL_DESCRIPTION, channelDescription)

    /** The notification on its own channel [channelId], at [importance]. Tapping it opens the app. */
    fun notification(context: Context, channelId: String, importance: Int): Notification {
        context.getSystemService(NotificationManager::class.java).createNotificationChannel(
            NotificationChannel(channelId, channelName, importance)
                .apply { description = channelDescription },
        )
        val openApp = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE,
        )
        return Notification.Builder(context, channelId)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setContentIntent(openApp)
            .setOngoing(true)
            .build()
    }

    companion object {
        const val ERROR_MISSING_ARGUMENT = "missing_argument"
        const val MESSAGE_MISSING_ARGUMENT = "title, text, channelName and channelDescription are required"

        private const val ARGUMENT_TITLE = "title"
        private const val ARGUMENT_TEXT = "text"
        private const val ARGUMENT_CHANNEL_NAME = "channelName"
        private const val ARGUMENT_CHANNEL_DESCRIPTION = "channelDescription"
        private const val KEY_TITLE = "notice_title"
        private const val KEY_TEXT = "notice_text"
        private const val KEY_CHANNEL_NAME = "channel_name"
        private const val KEY_CHANNEL_DESCRIPTION = "channel_description"

        /** The notice Dart sent with [call], or null when a part is missing. */
        fun of(call: MethodCall): OngoingNotice? = of(
            call.argument<String>(ARGUMENT_TITLE),
            call.argument<String>(ARGUMENT_TEXT),
            call.argument<String>(ARGUMENT_CHANNEL_NAME),
            call.argument<String>(ARGUMENT_CHANNEL_DESCRIPTION),
        )

        /** The notice kept with [writeTo], or null when none is kept. */
        fun readFrom(preferences: SharedPreferences): OngoingNotice? = of(
            preferences.getString(KEY_TITLE, null),
            preferences.getString(KEY_TEXT, null),
            preferences.getString(KEY_CHANNEL_NAME, null),
            preferences.getString(KEY_CHANNEL_DESCRIPTION, null),
        )

        private fun of(title: String?, text: String?, channelName: String?, channelDescription: String?) =
            if (title == null || text == null || channelName == null || channelDescription == null) {
                null
            } else {
                OngoingNotice(title, text, channelName, channelDescription)
            }
    }
}
