package com.fyp.safetysystem

import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * After the phone restarts or the app is updated, starts again what was
 * running, so it works before the app is opened: power-button SOS while it
 * is on (FR-2, D-037), and location in the background while an emergency
 * or a journey goes on (FR-24, FR-15, D-043, D-046). Each service starts the
 * Dart app.
 */
class BootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action !in STARTING_ACTIONS) {
            return
        }
        if (PowerButtonSettings(context).isOn) {
            start(context, PowerButtonService::class.java)
        }
        if (LocationSettings(context).isOn && LocationService.canStart(context)) {
            start(context, LocationService::class.java)
        }
    }

    private fun start(context: Context, service: Class<out Service>) {
        try {
            context.startForegroundService(Intent(context, service))
        } catch (error: IllegalStateException) {
            // The app opening later starts it again.
            Log.w(TAG, "${service.simpleName} could not start after a restart", error)
        }
    }

    private companion object {
        const val TAG = "BootReceiver"
        val STARTING_ACTIONS = setOf(Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_MY_PACKAGE_REPLACED)
    }
}
