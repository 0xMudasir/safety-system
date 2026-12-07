package com.fyp.safetysystem

import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.telephony.SmsManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicInteger

/**
 * Sends an SMS from the phone with Android's SmsManager, with no SMS gateway
 * (DEP-5, DECISIONS A3.16). A long or Urdu text goes in several parts (CI-5).
 * It answers "sent" once the network took every part, or "failed" if any part
 * failed, so the app can tell the user and offer to resend (FR-52). The Dart
 * side is `PlatformSmsSender`, through `lib/core/platform/`.
 */
class SmsChannel(private val context: Context) : MethodChannel.MethodCallHandler {

    /** Gives each message its own broadcast, so answers never mix. */
    private val messageCount = AtomicInteger()

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != METHOD_SEND) {
            result.notImplemented()
            return
        }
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
