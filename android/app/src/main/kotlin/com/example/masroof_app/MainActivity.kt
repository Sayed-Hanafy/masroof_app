
package com.example.masroof_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.masroof_app/app"
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "moveTaskToBack" -> {
                    result.success(moveTaskToBack(true))
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }
}
