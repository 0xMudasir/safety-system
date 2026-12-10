package com.fyp.safetysystem

import android.content.Context

/**
 * Whether [LocationService] should run, and its notification, kept on the
 * phone so the service and [BootReceiver] can read them before the app runs
 * (D-043). On while an emergency or a journey goes on (D-046).
 */
class LocationSettings(context: Context) {
    private val preferences = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)

    val isOn: Boolean
        get() = preferences.getBoolean(KEY_ON, false)

    /** The notice to show while it is on; null while it is off. */
    val notice: OngoingNotice?
        get() = if (isOn) OngoingNotice.readFrom(preferences) else null

    /** Keeps it on, with the [notice] to show, both at once. */
    fun turnOn(notice: OngoingNotice) {
        notice.writeTo(preferences.edit().putBoolean(KEY_ON, true)).commit()
    }

    fun turnOff() {
        preferences.edit().putBoolean(KEY_ON, false).commit()
    }

    private companion object {
        const val FILE = "background_location"
        const val KEY_ON = "on"
    }
}
