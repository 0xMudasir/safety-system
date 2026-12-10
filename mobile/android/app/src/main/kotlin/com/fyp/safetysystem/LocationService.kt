package com.fyp.safetysystem

import android.Manifest
import android.app.ActivityManager
import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.IBinder
import android.util.Log

/**
 * Keeps the app running with the phone's location while an emergency or a
 * journey is going on, so the Dart app records the location every 15 s also
 * with the app in the background or closed and the phone locked (FR-24,
 * FR-15, DECISIONS A5.6, A5.7, A3.13, D-043, D-046). Android requires an
 * ongoing notification (ADR-13, UI-5): it is silent and says nothing of an
 * emergency or a journey, so it shows as little as possible (FR-3). It starts the Dart app if it isn't running, for example
 * after the phone restarts, and Android starts it again if it is stopped.
 */
class LocationService : Service() {

    override fun onCreate() {
        super.onCreate()
        isRunning = true
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notice = LocationSettings(this).notice
        if (notice == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            startForeground(NOTIFICATION_ID, notification(this, notice), ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION)
        } catch (error: SecurityException) {
            // Location was taken away since canStart; the app goes on recording while it runs.
            Log.w(TAG, "Location in the background could not start", error)
            stopSelf()
            return START_NOT_STICKY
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
        const val NOTIFICATION_ID = 7002
        private const val CHANNEL_ID = "background_activity"
        private const val TAG = "BackgroundLocation"

        /** Whether the service runs in the app's process now. */
        @Volatile
        var isRunning = false
            private set

        fun notification(context: Context, notice: OngoingNotice): Notification =
            notice.notification(context, CHANNEL_ID, NotificationManager.IMPORTANCE_LOW)

        /**
         * Whether Android lets it start now: location must be allowed, and
         * from the background "Allow all the time" too, or Android 14 and
         * later refuse it. Onboarding asks for both (FR-50).
         */
        fun canStart(context: Context): Boolean {
            if (!isAllowed(context, Manifest.permission.ACCESS_FINE_LOCATION) &&
                !isAllowed(context, Manifest.permission.ACCESS_COARSE_LOCATION)
            ) {
                return false
            }
            if (isAllowed(context, Manifest.permission.ACCESS_BACKGROUND_LOCATION)) {
                return true
            }
            val app = ActivityManager.RunningAppProcessInfo()
            ActivityManager.getMyMemoryState(app)
            return app.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
        }

        private fun isAllowed(context: Context, permission: String) =
            context.checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED
    }
}
