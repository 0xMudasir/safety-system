package com.fyp.safetysystem

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.SystemClock
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Power-button SOS on Android (FR-2, HI-2, DECISIONS A5.9). Android reports
 * the power button to apps only as the screen turning on or off, so each of
 * those is sent to Dart with the time since the phone started; Dart matches
 * the pattern (UC-03 step 3). The switch turns [PowerButtonService] on and
 * off, which keeps the app running to hear the presses. The Dart side is
 * `PlatformPowerButton`, through `lib/core/platform/`.
 */
class PowerButtonChannel(private val context: Context) :
    MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val settings = PowerButtonSettings(context)
    private var screenReceiver: BroadcastReceiver? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, METHOD_CHANNEL).setMethodCallHandler(this)
        EventChannel(messenger, PRESS_CHANNEL).setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_IS_ON -> result.success(settings.isOn)
            METHOD_TURN_ON -> withNotice(call, result) { notice ->
                settings.turnOn(notice)
                startService(result, offIfRefused = true)
            }
            METHOD_KEEP_LISTENING -> withNotice(call, result) { notice -> keepListening(notice, result) }
            METHOD_TURN_OFF -> {
                settings.turnOff()
                context.stopService(Intent(context, PowerButtonService::class.java))
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun withNotice(
        call: MethodCall,
        result: MethodChannel.Result,
        use: (PowerButtonNotice) -> Unit,
    ) {
        val title = call.argument<String>(ARGUMENT_TITLE)
        val text = call.argument<String>(ARGUMENT_TEXT)
        val channelName = call.argument<String>(ARGUMENT_CHANNEL_NAME)
        val channelDescription = call.argument<String>(ARGUMENT_CHANNEL_DESCRIPTION)
        if (title == null || text == null || channelName == null || channelDescription == null) {
            result.error(ERROR_MISSING_ARGUMENT, MESSAGE_MISSING_ARGUMENT, null)
            return
        }
        use(PowerButtonNotice(title, text, channelName, channelDescription))
    }

    /**
     * While the service runs, for example after it started the app with no
     * screen, only its notification changes: Android may refuse a new start
     * from the background.
     */
    private fun keepListening(notice: PowerButtonNotice, result: MethodChannel.Result) {
        when {
            !settings.isOn -> result.success(null)
            PowerButtonService.isRunning -> {
                settings.turnOn(notice)
                PowerButtonNotification.update(context, notice)
                result.success(null)
            }
            else -> {
                settings.turnOn(notice)
                startService(result, offIfRefused = false)
            }
        }
    }

    /**
     * Android may refuse to start it, for example from the background. The
     * user's own turn-on then fails and leaves it off; otherwise it stays on,
     * and opening the app or restarting the phone starts it again.
     */
    private fun startService(result: MethodChannel.Result, offIfRefused: Boolean) {
        try {
            context.startForegroundService(Intent(context, PowerButtonService::class.java))
            result.success(null)
        } catch (error: IllegalStateException) {
            if (offIfRefused) {
                settings.turnOff()
            }
            result.error(ERROR_NOT_STARTED, error.message, null)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(receiverContext: Context, intent: Intent) {
                events.success(SystemClock.elapsedRealtime())
            }
        }
        val filter = IntentFilter(Intent.ACTION_SCREEN_ON).apply {
            addAction(Intent.ACTION_SCREEN_OFF)
        }
        // Only the system sends these; it reaches a receiver that isn't exported.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(receiver, filter)
        }
        screenReceiver = receiver
    }

    override fun onCancel(arguments: Any?) {
        screenReceiver?.let(context::unregisterReceiver)
        screenReceiver = null
    }

    private companion object {
        const val METHOD_CHANNEL = "com.fyp.safetysystem/power_button"
        const val PRESS_CHANNEL = "com.fyp.safetysystem/power_button/presses"
        const val METHOD_IS_ON = "isOn"
        const val METHOD_TURN_ON = "turnOn"
        const val METHOD_KEEP_LISTENING = "keepListening"
        const val METHOD_TURN_OFF = "turnOff"
        const val ARGUMENT_TITLE = "title"
        const val ARGUMENT_TEXT = "text"
        const val ARGUMENT_CHANNEL_NAME = "channelName"
        const val ARGUMENT_CHANNEL_DESCRIPTION = "channelDescription"
        const val ERROR_MISSING_ARGUMENT = "missing_argument"
        const val MESSAGE_MISSING_ARGUMENT = "title, text, channelName and channelDescription are required"
        const val ERROR_NOT_STARTED = "not_started"
    }
}
