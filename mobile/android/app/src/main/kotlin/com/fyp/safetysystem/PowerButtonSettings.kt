package com.fyp.safetysystem

import android.content.Context

/** What the ongoing notification says while power-button SOS is on, in the user's language. */
data class PowerButtonNotice(
    val title: String,
    val text: String,
    val channelName: String,
    val channelDescription: String,
)

/**
 * Power-button SOS's switch and notification, kept on this phone only (team,
 * D-037), so [PowerButtonBootReceiver] can read them before the app runs.
 * Off until the user turns it on.
 */
class PowerButtonSettings(context: Context) {
    private val preferences = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    val isOn: Boolean
        get() = preferences.getBoolean(KEY_ON, false)

    val notice: PowerButtonNotice?
        get() {
            val title = preferences.getString(KEY_TITLE, null)
            val text = preferences.getString(KEY_TEXT, null)
            val channelName = preferences.getString(KEY_CHANNEL_NAME, null)
            val channelDescription = preferences.getString(KEY_CHANNEL_DESCRIPTION, null)
            return if (title == null || text == null || channelName == null || channelDescription == null) {
                null
            } else {
                PowerButtonNotice(title, text, channelName, channelDescription)
            }
        }

    /** Keeps the switch on, with the [notice] to show, both at once. */
    fun turnOn(notice: PowerButtonNotice) {
        preferences.edit()
            .putBoolean(KEY_ON, true)
            .putString(KEY_TITLE, notice.title)
            .putString(KEY_TEXT, notice.text)
            .putString(KEY_CHANNEL_NAME, notice.channelName)
            .putString(KEY_CHANNEL_DESCRIPTION, notice.channelDescription)
            .commit()
    }

    fun turnOff() {
        preferences.edit().putBoolean(KEY_ON, false).commit()
    }

    private companion object {
        const val FILE = "power_button_sos"
        const val KEY_ON = "on"
        const val KEY_TITLE = "notice_title"
        const val KEY_TEXT = "notice_text"
        const val KEY_CHANNEL_NAME = "channel_name"
        const val KEY_CHANNEL_DESCRIPTION = "channel_description"
    }
}
