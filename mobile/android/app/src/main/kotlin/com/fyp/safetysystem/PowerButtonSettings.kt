package com.fyp.safetysystem

import android.content.Context

/**
 * Power-button SOS's switch and notification, kept on this phone only (team,
 * D-037), so [BootReceiver] can read them before the app runs. Off until the
 * user turns it on.
 */
class PowerButtonSettings(context: Context) {
    private val preferences = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    val isOn: Boolean
        get() = preferences.getBoolean(KEY_ON, false)

    val notice: OngoingNotice?
        get() = OngoingNotice.readFrom(preferences)

    /** Keeps the switch on, with the [notice] to show, both at once. */
    fun turnOn(notice: OngoingNotice) {
        notice.writeTo(preferences.edit().putBoolean(KEY_ON, true)).commit()
    }

    fun turnOff() {
        preferences.edit().putBoolean(KEY_ON, false).commit()
    }

    private companion object {
        const val FILE = "power_button_sos"
        const val KEY_ON = "on"
    }
}
