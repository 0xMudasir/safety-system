package com.fyp.safetysystem

import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

/**
 * The app's screen. It shows the process's one engine ([AppEngine]) and
 * leaves it running when it closes, so the Dart app goes on in the
 * background while power-button SOS is on (D-037).
 */
class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine = AppEngine.get(context)

    override fun shouldDestroyEngineWithHost(): Boolean = false
}
