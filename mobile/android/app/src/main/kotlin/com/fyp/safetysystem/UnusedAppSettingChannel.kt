package com.fyp.safetysystem

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * "Pause app activity if unused" (Android 11 and later), which the app needs
 * off (FR-50) and permission_handler doesn't cover (DECISIONS A3.7). The Dart
 * side is `PluginPhoneAccess`, through `lib/core/platform/`.
 */
class UnusedAppSettingChannel(private val context: Context) :
    MethodChannel.MethodCallHandler {

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_IS_OFF -> result.success(isOff())
            METHOD_OPEN_SETTINGS -> {
                openSettings()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** Null before Android 11, which has no such setting. */
    private fun isOff(): Boolean? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            context.packageManager.isAutoRevokeWhitelisted
        } else {
            null
        }

    /**
     * The app's page in the phone's settings, where the switch is. The
     * channel lives as long as the app's engine, not its screen, so the page
     * opens as a task of its own (D-037).
     */
    private fun openSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            context.startActivity(
                Intent(
                    Intent.ACTION_AUTO_REVOKE_PERMISSIONS,
                    Uri.fromParts(PACKAGE_SCHEME, context.packageName, null),
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    private companion object {
        const val CHANNEL = "com.fyp.safetysystem/unused_app_setting"
        const val METHOD_IS_OFF = "isOff"
        const val METHOD_OPEN_SETTINGS = "openSettings"
        const val PACKAGE_SCHEME = "package"
    }
}
