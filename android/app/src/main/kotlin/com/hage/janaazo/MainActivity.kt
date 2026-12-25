package com.hage.janaazo

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Opens WhatsApp (https://wa.me/...) or the email app (mailto:...) for
    // the contact card in Settings; tel: links open the dialer (ACTION_DIAL,
    // no permission needed).
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hagaha/external")
            .setMethodCallHandler { call, result ->
                if (call.method != "open") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val url = call.arguments as? String
                if (url == null) {
                    result.success(false)
                    return@setMethodCallHandler
                }
                result.success(intentsFor(Uri.parse(url)).any(::tryStart))
            }
    }

    /** The ways to open [uri], best first. */
    private fun intentsFor(uri: Uri): List<Intent> {
        val action = if (uri.scheme == "tel") Intent.ACTION_DIAL else Intent.ACTION_VIEW
        val general = Intent(action, uri).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val appId = if (uri.host == "play.google.com") uri.getQueryParameter("id") else null
        if (appId == null) return listOf(general)
        // Name the Play Store app, as Google advises, so the update button
        // goes straight to it. The browser is the last resort.
        return listOf(
            Intent(Intent.ACTION_VIEW, uri).setPackage(PLAY_STORE),
            Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$appId")).setPackage(PLAY_STORE),
            general,
        )
    }

    /** False when nothing could open it (no such app, or it refused). */
    private fun tryStart(intent: Intent): Boolean =
        try {
            startActivity(intent)
            true
        } catch (e: RuntimeException) {
            false
        }

    private companion object {
        const val PLAY_STORE = "com.android.vending"
    }
}
