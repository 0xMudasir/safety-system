package com.fyp.safetysystem

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Starts [PowerButtonService] again after the phone restarts or the app is
 * updated, if power-button SOS is on, so it works before the app is opened
 * (FR-2, D-037).
 */
class PowerButtonBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in STARTING_ACTIONS || !PowerButtonSettings(context).isOn) {
            return
        }
        try {
            context.startForegroundService(Intent(context, PowerButtonService::class.java))
        } catch (error: IllegalStateException) {
            // The app opening later starts it again (keepListening).
            Log.w(TAG, "Power-button SOS could not start after a restart", error)
        }
    }

    private companion object {
        const val TAG = "PowerButtonSos"
        val STARTING_ACTIONS = setOf(Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED)
    }
}
