package com.bashar.luxurygifts

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.ArrayList

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.bashar.luxurygifts/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "sendWhatsApp") {
                val phone = call.argument<String>("phone") ?: ""
                val message = call.argument<String>("message") ?: ""
                val imagePaths = call.argument<List<String>>("imagePaths") ?: emptyList()

                try {
                    val sent = sendToWhatsApp(phone, message, imagePaths)
                    result.success(sent)
                } catch (e: Exception) {
                    result.error("WHATSAPP_ERROR", e.localizedMessage ?: "Failed to open WhatsApp", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun isPackageInstalled(pkgName: String): Boolean {
        return try {
            packageManager.getPackageInfo(pkgName, 0)
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun sendToWhatsApp(phone: String, message: String, imagePaths: List<String>): Boolean {
        val cleanPhone = phone.replace(Regex("[^0-9]"), "")
        val targetPackage = when {
            isPackageInstalled("com.whatsapp") -> "com.whatsapp"
            isPackageInstalled("com.whatsapp.w4b") -> "com.whatsapp.w4b"
            else -> null
        }

        val validUris = ArrayList<Uri>()
        for (path in imagePaths) {
            val file = File(path)
            if (file.exists()) {
                val uri = FileProvider.getUriForFile(
                    this,
                    "${applicationContext.packageName}.fileprovider",
                    file
                )
                validUris.add(uri)
            }
        }

        // If no images, open WhatsApp directly to the store number with the message
        if (validUris.isEmpty()) {
            val encodedMsg = Uri.encode(message)
            val uri = Uri.parse("https://api.whatsapp.com/send?phone=$cleanPhone&text=$encodedMsg")
            val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                if (targetPackage != null) setPackage(targetPackage)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            return true
        }

        // If images exist, send directly to WhatsApp JID with attached image(s) and caption
        val intent = if (validUris.size == 1) {
            Intent(Intent.ACTION_SEND).apply {
                type = "image/*"
                putExtra(Intent.EXTRA_STREAM, validUris[0])
                putExtra(Intent.EXTRA_TEXT, message)
            }
        } else {
            Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                type = "image/*"
                putParcelableArrayListExtra(Intent.EXTRA_STREAM, validUris)
                putExtra(Intent.EXTRA_TEXT, message)
            }
        }

        intent.putExtra("jid", "$cleanPhone@s.whatsapp.net")
        intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        if (targetPackage != null) {
            intent.setPackage(targetPackage)
            for (uri in validUris) {
                grantUriPermission(targetPackage, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(intent)
            return true
        } else {
            // Fallback to WhatsApp web link if app not installed
            val encodedMsg = Uri.encode(message)
            val webIntent = Intent(Intent.ACTION_VIEW, Uri.parse("https://api.whatsapp.com/send?phone=$cleanPhone&text=$encodedMsg"))
            webIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(webIntent)
            return false
        }
    }
}
