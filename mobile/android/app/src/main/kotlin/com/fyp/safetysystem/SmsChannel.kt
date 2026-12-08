package com.fyp.safetysystem

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.telephony.SmsManager
import android.telephony.TelephonyManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicInteger

/**
 * Sends an SMS from the phone with Android's SmsManager, with no SMS gateway
 * (DEP-5, DECISIONS A3.16). A long or Urdu text goes in several parts (CI-5).
 * It answers "sent" once the network took every part, or "failed" if any part
 * failed, so the app can tell the user and offer to resend (FR-52). Before an
 * emergency alert it also answers whether an SMS can go at all (FR-23). The
 * Dart side is `PlatformSmsSender`, through `lib/core/platform/`.
 */
class SmsChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    /** Gives each message its own broadcast, so answers never mix. */
    private val messageCount = AtomicInteger()

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_CAN_SEND -> result.success(canSend())
            METHOD_SEND -> onSend(call, result)
            else -> result.notImplemented()
        }
    }

    /**
     * The SMS fallback conditions of FR-23: the SMS permission, a phone that
     * sends SMS, a ready SIM, and a mobile network the phone is registered on
     * (no network operator means no service, as in airplane mode).
     */
    private fun canSend(): Boolean {
        val telephony = context.getSystemService(TelephonyManager::class.java) ?: return false
        return context.checkSelfPermission(Manifest.permission.SEND_SMS) ==
            PackageManager.PERMISSION_GRANTED &&
            context.packageManager.hasSystemFeature(smsFeature()) &&
            telephony.simState == TelephonyManager.SIM_STATE_READY &&
            telephony.networkOperator.isNotEmpty()
    }

    private fun smsFeature(): String =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            PackageManager.FEATURE_TELEPHONY_MESSAGING
        } else {
            PackageManager.FEATURE_TELEPHONY
        }

    private fun onSend(call: MethodCall, result: MethodChannel.Result) {
        val phoneNumber = call.argument<String>(ARGUMENT_PHONE_NUMBER)
        val text = call.argument<String>(ARGUMENT_TEXT)
        if (phoneNumber == null || text == null) {
            result.error(ERROR_MISSING_ARGUMENT, MESSAGE_MISSING_ARGUMENT, null)
            return
        }
        send(phoneNumber, text, result)
    }

    private fun send(phoneNumber: String, text: String, result: MethodChannel.Result) {
        val smsManager = smsManager()
        val parts = smsManager.divideMessage(text)
        val action = "${context.packageName}$ACTION_SENT_SUFFIX${messageCount.incrementAndGet()}"
        val receiver = SentReceiver(parts.size, result)
        registerReceiver(receiver, IntentFilter(action))
        val sentIntents = ArrayList(parts.indices.map { part -> sentIntent(action, part) })
        try {
            smsManager.sendMultipartTextMessage(phoneNumber, null, parts, sentIntents, null)
        } catch (error: RuntimeException) {
            // No permission, or a number or text the phone refuses.
            context.unregisterReceiver(receiver)
            result.success(OUTCOME_FAILED)
        }
    }

    private fun smsManager(): SmsManager =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            context.getSystemService(SmsManager::class.java)
        } else {
            @Suppress("DEPRECATION")
            SmsManager.getDefault()
        }

    /** Only this app can send the broadcast: the intent names the app. */
    private fun sentIntent(action: String, part: Int): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            part,
            Intent(action).setPackage(context.packageName),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_ONE_SHOT,
        )

    private fun registerReceiver(receiver: BroadcastReceiver, filter: IntentFilter) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(receiver, filter)
        }
    }

    /** Counts the parts the network answered for, then answers Dart once. */
    private inner class SentReceiver(
        private var partsLeft: Int,
        private val result: MethodChannel.Result,
    ) : BroadcastReceiver() {
        private var failed = false

        override fun onReceive(receiverContext: Context, intent: Intent) {
            if (resultCode != Activity.RESULT_OK) {
                failed = true
            }
            partsLeft -= 1
            if (partsLeft == 0) {
                context.unregisterReceiver(this)
                result.success(if (failed) OUTCOME_FAILED else OUTCOME_SENT)
            }
        }
    }

    private companion object {
        const val CHANNEL = "com.fyp.safetysystem/sms"
        const val METHOD_CAN_SEND = "canSend"
        const val METHOD_SEND = "send"
        const val ARGUMENT_PHONE_NUMBER = "phoneNumber"
        const val ARGUMENT_TEXT = "text"
        const val OUTCOME_SENT = "sent"
        const val OUTCOME_FAILED = "failed"
        const val ACTION_SENT_SUFFIX = ".SMS_SENT."
        const val ERROR_MISSING_ARGUMENT = "missing_argument"
        const val MESSAGE_MISSING_ARGUMENT = "phoneNumber and text are required"
    }
}
