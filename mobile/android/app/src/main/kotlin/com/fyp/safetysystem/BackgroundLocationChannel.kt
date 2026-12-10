package com.fyp.safetysystem

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Location in the background (FR-15, FR-24, ADR-13, D-043, D-046): Dart
 * starts [LocationService] when an emergency or a journey starts or goes on
 * after a restart, and stops it once neither goes on. The Dart side is
 * `PlatformBackgroundLocation`, through `lib/core/platform/`.
 */
class BackgroundLocationChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    private val settings = LocationSettings(context)

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_START -> start(call, result)
            METHOD_STOP -> {
                settings.turnOff()
                context.stopService(Intent(context, LocationService::class.java))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /**
     * Kept on even when Android refuses it now, so a restart of the phone
     * tries again while the emergency or the journey goes on. While the service runs, for
     * example after it started the app with no screen, only its notification
     * changes: Android may refuse a new start from the background.
     */
    private fun start(call: MethodCall, result: MethodChannel.Result) {
        val notice = OngoingNotice.of(call)
        if (notice == null) {
            result.error(OngoingNotice.ERROR_MISSING_ARGUMENT, OngoingNotice.MESSAGE_MISSING_ARGUMENT, null)
            return
        }
        settings.turnOn(notice)
        when {
            LocationService.isRunning -> {
                context.getSystemService(NotificationManager::class.java)
                    .notify(LocationService.NOTIFICATION_ID, LocationService.notification(context, notice))
                result.success(null)
            }
            !LocationService.canStart(context) -> result.error(ERROR_NOT_ALLOWED, MESSAGE_NOT_ALLOWED, null)
            else -> try {
                context.startForegroundService(Intent(context, LocationService::class.java))
                result.success(null)
            } catch (error: IllegalStateException) {
                result.error(ERROR_NOT_STARTED, error.message, null)
            }
        }
    }

    private companion object {
        const val CHANNEL = "com.fyp.safetysystem/background_location"
        const val METHOD_START = "start"
        const val METHOD_STOP = "stop"
        const val ERROR_NOT_ALLOWED = "not_allowed"
        const val MESSAGE_NOT_ALLOWED = "Location in the background is not allowed"
        const val ERROR_NOT_STARTED = "not_started"
    }
}
