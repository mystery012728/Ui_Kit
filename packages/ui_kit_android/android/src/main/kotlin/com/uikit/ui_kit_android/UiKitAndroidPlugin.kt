package com.uikit.ui_kit_android

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import androidx.appcompat.app.AlertDialog
import com.google.android.material.bottomsheet.BottomSheetDialog
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** Genuine Android / Material host for UI_KIT native presentation APIs. */
class UiKitAndroidPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware {
    private lateinit var channel: MethodChannel
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "isAvailable" -> result.success(true)
            "getCapabilities" -> result.success(capabilities())
            "showAlert" -> showAlert(call, result)
            "showActionSheet" -> showActionSheet(call, result)
            "share" -> share(call, result)
            "getPlatformVersion" ->
                result.success("Android ${Build.VERSION.RELEASE}")
            else -> result.notImplemented()
        }
    }

    private fun capabilities(): Map<String, Any> {
        return mapOf(
            "platform" to "android",
            "osVersion" to (Build.VERSION.RELEASE ?: "unknown"),
            "apiVersion" to API_VERSION,
            "features" to mapOf(
                "alert" to true,
                "actionSheet" to true,
                "share" to true,
                "liquidGlass" to false,
                "materialYou" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S),
                "edgeToEdge" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R),
                "haptics" to true,
            ),
            "nativeComponents" to listOf(
                "UIKitDialog",
                "UIKitAlert",
                "UIKitActionSheet",
                "UIKitShareSheet",
            ),
        )
    }

    private fun showAlert(call: MethodCall, result: Result) {
        val act = activity
        if (act == null) {
            result.error("no_activity", "No Activity for alert", null)
            return
        }
        val title = call.argument<String>("title") ?: ""
        val message = call.argument<String>("message")
        val actions = call.argument<List<Map<String, Any?>>>("actions") ?: emptyList()
        var completed = false

        act.runOnUiThread {
            val builder = AlertDialog.Builder(act)
                .setTitle(title)
                .setMessage(message)
                .setCancelable(true)
                .setOnCancelListener {
                    if (!completed) {
                        completed = true
                        result.success(null)
                    }
                }

            fun finish(id: String?) {
                if (!completed) {
                    completed = true
                    result.success(id)
                }
            }

            when {
                actions.isEmpty() -> {
                    builder.setPositiveButton("OK") { _, _ -> finish(null) }
                }
                actions.size == 1 -> {
                    val action = actions[0]
                    val id = action["id"] as? String
                    val label = action["title"] as? String ?: "OK"
                    builder.setPositiveButton(label) { _, _ -> finish(id) }
                }
                else -> {
                    val positive = actions.last()
                    val negative = actions.first()
                    builder.setNegativeButton(negative["title"] as? String ?: "Cancel") { _, _ ->
                        finish(negative["id"] as? String)
                    }
                    builder.setPositiveButton(positive["title"] as? String ?: "OK") { _, _ ->
                        finish(positive["id"] as? String)
                    }
                    if (actions.size > 2) {
                        val neutral = actions[1]
                        builder.setNeutralButton(neutral["title"] as? String ?: "Action") { _, _ ->
                            finish(neutral["id"] as? String)
                        }
                    }
                }
            }
            builder.show()
        }
    }

    private fun showActionSheet(call: MethodCall, result: Result) {
        val act = activity
        if (act == null) {
            result.error("no_activity", "No Activity for sheet", null)
            return
        }
        val title = call.argument<String>("title")
        val message = call.argument<String>("message")
        val actions = call.argument<List<Map<String, Any?>>>("actions") ?: emptyList()
        val cancel = call.argument<Map<String, Any?>>("cancelAction")
        var completed = false

        act.runOnUiThread {
            fun finish(id: String?) {
                if (!completed) {
                    completed = true
                    result.success(id)
                }
            }

            val dialog = BottomSheetDialog(act)
            val container = LinearLayout(act).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(48, 48, 48, 48)
            }
            if (title != null) {
                container.addView(
                    TextView(act).apply {
                        text = title
                        textSize = 18f
                        setPadding(0, 0, 0, 16)
                    },
                )
            }
            if (message != null) {
                container.addView(
                    TextView(act).apply {
                        text = message
                        setPadding(0, 0, 0, 24)
                    },
                )
            }
            actions.forEach { action ->
                val id = action["id"] as? String ?: return@forEach
                val label = action["title"] as? String ?: "Action"
                val role = action["role"] as? String ?: "normal"
                container.addView(
                    Button(act).apply {
                        text = label
                        if (role == "destructive") {
                            setTextColor(0xFFB00020.toInt())
                        }
                        setOnClickListener {
                            dialog.dismiss()
                            finish(id)
                        }
                    },
                )
            }
            if (cancel != null) {
                val id = cancel["id"] as? String ?: "cancel"
                val label = cancel["title"] as? String ?: "Cancel"
                container.addView(
                    Button(act).apply {
                        text = label
                        setOnClickListener {
                            dialog.dismiss()
                            finish(id)
                        }
                    },
                )
            }
            dialog.setContentView(container)
            dialog.setOnCancelListener { finish(null) }
            dialog.show()
        }
    }

    private fun share(call: MethodCall, result: Result) {
        val act = activity
        if (act == null) {
            result.error("no_activity", "No Activity for share", null)
            return
        }
        val text = call.argument<String>("text") ?: ""
        val subject = call.argument<String>("subject")
        val intent = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_TEXT, text)
            if (!subject.isNullOrEmpty()) {
                putExtra(Intent.EXTRA_SUBJECT, subject)
            }
        }
        act.startActivity(Intent.createChooser(intent, subject ?: "Share"))
        result.success(null)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    companion object {
        private const val CHANNEL = "com.uikit.native"
        private const val API_VERSION = 1
    }
}
