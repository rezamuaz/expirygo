package com.rezamuaz.expirygo

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "expirygo/widget")
        channel?.setMethodCallHandler { call, result ->
            if (call.method == "getInitialAction") {
                result.success(consumeQuickAdd())
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (consumeQuickAdd()) {
            channel?.invokeMethod("quickAdd", null)
        }
    }

    private fun consumeQuickAdd(): Boolean {
        val flag = intent?.getBooleanExtra("quick_add", false) ?: false
        if (flag) {
            intent?.removeExtra("quick_add")
        }
        return flag
    }
}
