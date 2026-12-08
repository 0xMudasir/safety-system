package com.fyp.safetysystem

import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder

/**
 * Keeps the app running while power-button SOS is on, so it hears the
 * presses with the app closed and the phone locked (FR-2, D-037). Android
 * requires an ongoing notification for it, [PowerButtonNotification]. It
 * starts the Dart app if it isn't running, for example after the phone
 * restarts, and Android starts it again if it is stopped.
 */
class PowerButtonService : Service() {

    override fun onCreate() {
        super.onCreate()
        isRunning = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notice = PowerButtonSettings(this).notice
        if (notice == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        val notification = PowerButtonNotification.build(this, notice)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(PowerButtonNotification.ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(PowerButtonNotification.ID, notification)
        }
        AppEngine.runWithoutScreen(this)
        return START_STICKY
    }

    override fun onDestroy() {
        isRunning = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        /** Whether the service runs in the app's process now. */
        @Volatile
        var isRunning = false
            private set
    }
}
