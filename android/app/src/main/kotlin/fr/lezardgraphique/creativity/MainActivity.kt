package fr.lezardgraphique.creativity

import android.content.Intent
import android.net.Uri
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "fr.lezardgraphique.creativity/editor"
        private const val MAX_IMAGE_BYTES = 20 * 1024 * 1024
    }

    private var pendingPickResult: MethodChannel.Result? = null

    private val imagePicker = registerForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        val result = pendingPickResult
        pendingPickResult = null
        if (result == null) return@registerForActivityResult
        if (uri == null) {
            result.success(null)
        } else {
            readImage(uri, result)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutable.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "pickImage" -> {
                    if (pendingPickResult != null) {
                        result.error("image_picker_busy", "Une sélection d’image est déjà en cours.", null)
                    } else {
                        pendingPickResult = result
                        imagePicker.launch("image/*")
                    }
                }
                "sharePng" -> sharePng(call, result)
                else -> result.notImplemented()
            }
        }
    }

    private fun readImage(uri: Uri, result: MethodChannel.Result) {
        Thread {
            try {
                val bytes = contentResolver.openInputStream(uri)?.use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(8192)
                    while (true) {
                        val count = input.read(buffer)
                        if (count == -1) break
                        if (output.size() + count > MAX_IMAGE_BYTES) {
                            throw IllegalStateException("Image trop lourde (20 Mo maximum).")
                        }
                        output.write(buffer, 0, count)
                    }
                    output.toByteArray()
                } ?: throw IllegalStateException("Impossible de lire cette image.")
                runOnUiThread { result.success(bytes) }
            } catch (error: Exception) {
                runOnUiThread {
                    result.error("image_picker_error", error.localizedMessage, null)
                }
            }
        }.start()
    }

    private fun sharePng(call: MethodCall, result: MethodChannel.Result) {
        try {
            val bytes = call.argument<ByteArray>("bytes")
                ?: throw IllegalArgumentException("Le PNG est vide.")
            val exportDirectory = File(cacheDir, "exports").apply { mkdirs() }
            val file = File(exportDirectory, "creativity-${System.currentTimeMillis()}.png")
            file.writeBytes(bytes)
            val uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(shareIntent, "Partager le design"))
            result.success(null)
        } catch (error: Exception) {
            result.error("export_error", error.localizedMessage, null)
        }
    }
}
