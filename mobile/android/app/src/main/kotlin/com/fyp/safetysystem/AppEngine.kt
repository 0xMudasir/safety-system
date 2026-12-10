package com.fyp.safetysystem

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor

/**
 * The app's one Flutter engine, which runs the Dart app. It belongs to the
 * process, not to the screen: `MainActivity` shows it while the app is open,
 * and [PowerButtonService] or [LocationService] keeps it running when the
 * screen is gone, so power-button SOS (FR-2, DECISIONS D-037), the
 * location of an emergency (FR-24, D-043) and of a journey (FR-15, D-046)
 * work with the app closed and the phone locked. The app's own platform channels are registered here, once.
 */
object AppEngine {
    private const val ENGINE_ID = "pingo"

    /** The engine, made the first time. Dart starts when [runWithoutScreen] or the screen runs it. */
    fun get(context: Context): FlutterEngine =
        FlutterEngineCache.getInstance().get(ENGINE_ID) ?: create(context.applicationContext)

    /** Runs the Dart app with no screen, unless it is running already. */
    fun runWithoutScreen(context: Context) {
        val executor = get(context).dartExecutor
        if (!executor.isExecutingDart) {
            executor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        }
    }

    private fun create(context: Context): FlutterEngine {
        val engine = FlutterEngine(context)
        val messenger = engine.dartExecutor.binaryMessenger
        UnusedAppSettingChannel(context).register(messenger)
        SmsChannel(context).register(messenger)
        PowerButtonChannel(context).register(messenger)
        BackgroundLocationChannel(context).register(messenger)
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
        return engine
    }
}
