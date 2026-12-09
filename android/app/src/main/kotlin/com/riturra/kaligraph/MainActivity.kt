package com.riturra.kaligraph

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var pendingExport: Pair<File, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zengraph/exports")
            .setMethodCallHandler { call, result ->
                val path = call.argument<String>("path")
                val name = call.argument<String>("name")
                when {
                    call.method != "savePdf" || path == null || name == null -> result.notImplemented()
                    pendingExport != null -> result.error("busy", "Ya hay una exportación en curso.", null)
                    else -> {
                        pendingExport = File(path) to result
                        try {
                            startActivityForResult(Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "application/pdf"
                                putExtra(Intent.EXTRA_TITLE, name)
                            }, EXPORT_PDF)
                        } catch (error: Exception) {
                            pendingExport = null
                            result.error("picker", error.message, null)
                        }
                    }
                }
            }
    }

    @Deprecated("FlutterActivity forwards legacy activity results.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != EXPORT_PDF) return
        val (file, result) = pendingExport ?: return
        pendingExport = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return
        }
        Thread {
            try {
                val output = contentResolver.openOutputStream(uri) ?: error("No se pudo abrir el PDF.")
                output.use { destination -> file.inputStream().use { it.copyTo(destination) } }
                runOnUiThread { result.success(true) }
            } catch (error: Exception) {
                runOnUiThread { result.error("write", error.message, null) }
            }
        }.start()
    }

    companion object {
        private const val EXPORT_PDF = 14019
    }
}
