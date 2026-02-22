package com.example.ai_im_demo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.FileOutputStream
import java.io.InputStream

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.ai_im_demo/assets"
        ).setMethodCallHandler { call, result ->
            if (call.method == "copyAssetToFile") {
                val assetPath = call.argument<String>("assetPath")
                val targetPath = call.argument<String>("targetPath")
                if (assetPath == null || targetPath == null) {
                    result.error("INVALID_ARGS", "assetPath and targetPath required", null)
                    return@setMethodCallHandler
                }
                try {
                    copyAssetToFileInChunks(assetPath, targetPath)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("COPY_FAILED", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun copyAssetToFileInChunks(assetPath: String, targetPath: String) {
        val buffer = ByteArray(1024 * 1024) // 1MB chunks
        // Flutter packs assets under flutter_assets/ in the APK
        val openPath = if (assetPath.startsWith("flutter_assets/")) assetPath else "flutter_assets/$assetPath"
        assets.open(openPath).use { input: InputStream ->
            FileOutputStream(targetPath).use { output ->
                var len: Int
                while (input.read(buffer).also { len = it } != -1) {
                    output.write(buffer, 0, len)
                }
            }
        }
    }
}
