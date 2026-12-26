package com.example.python_host

import com.chaquo.python.Python
import com.chaquo.python.android.AndroidPlatform
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.python_host/python")
            .setMethodCallHandler { call, result ->
                if (call.method != "runCode") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val code = call.argument<String>("code") ?: ""
                executor.execute {
                    try {
                        if (!Python.isStarted()) Python.start(AndroidPlatform(applicationContext))
                        val output = Python.getInstance().getModule("runner")
                            .callAttr("run_code", code)?.toString() ?: ""
                        runOnUiThread { result.success(mapOf("output" to output, "error" to "")) }
                    } catch (e: Exception) {
                        runOnUiThread {
                            result.success(mapOf("output" to "", "error" to (e.message ?: e.toString())))
                        }
                    }
                }
            }
    }

    override fun onDestroy() {
        executor.shutdownNow()
        super.onDestroy()
    }
}
