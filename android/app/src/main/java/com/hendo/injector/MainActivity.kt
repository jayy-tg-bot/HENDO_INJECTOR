package com.hendo.injector

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import rikka.shizuku.Shizuku
import com.hendo.injector.engine.HendoEngine
import com.hendo.injector.engine.DocumentPatcher

class MainActivity : FlutterActivity() {

    private val scope = CoroutineScope(Dispatchers.Main)
    private var lifecycleSink: EventChannel.EventSink? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Request MANAGE_EXTERNAL_STORAGE on Android 11+
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            if (!Environment.isExternalStorageManager()) {
                val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
                intent.data = Uri.parse("package:$packageName")
                startActivity(intent)
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ── Method channel ───────────────────────────────────────────
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.hendo.injector/engine"
        ).setMethodCallHandler { call, result ->
            when (call.method) {

                "findGame" -> {
                    val game = HendoEngine.findGame(this)
                    result.success(game)
                }

                "storageGranted" -> {
                    result.success(HendoEngine.storageGranted(this))
                }

                "openStorageSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                        val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
                        intent.data = Uri.parse("package:$packageName")
                        startActivity(intent)
                    } else {
                        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                        intent.data = Uri.parse("package:$packageName")
                        startActivity(intent)
                    }
                    result.success(null)
                }

                "shizukuState" -> {
                    result.success(HendoEngine.shizukuState())
                }

                "requestShizukuPermission" -> {
                    HendoEngine.requestShizukuPermission()
                    result.success(null)
                }

                "bindShizuku" -> {
                    result.success(null)
                }

                "downloadFile" -> {
                    val url  = call.argument<String>("url") ?: return@setMethodCallHandler result.success(false)
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.success(false)
                    scope.launch {
                        val ok = HendoEngine.downloadFile(url, path)
                        result.success(ok)
                    }
                }

                "unzip" -> {
                    val source = call.argument<String>("source") ?: return@setMethodCallHandler result.success(false)
                    val target = call.argument<String>("target") ?: return@setMethodCallHandler result.success(false)
                    scope.launch {
                        val ok = HendoEngine.unzip(source, target)
                        result.success(ok)
                    }
                }

                "listZipEntries" -> {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.success(emptyList<Any>())
                    scope.launch {
                        val entries = HendoEngine.listZipEntries(path)
                        result.success(entries)
                    }
                }

                "deleteFiles" -> {
                    val paths = call.argument<List<String>>("paths") ?: emptyList()
                    scope.launch {
                        val ok = HendoEngine.deleteFiles(paths)
                        result.success(ok)
                    }
                }

                "deleteFolder" -> {
                    val path = call.argument<String>("path") ?: return@setMethodCallHandler result.success(false)
                    scope.launch {
                        val ok = HendoEngine.deleteFolder(path)
                        result.success(ok)
                    }
                }

                "clearRepairMarkers" -> {
                    val assetsDir = call.argument<String>("assetsDir") ?: ""
                    val dataDir   = call.argument<String>("dataDir") ?: ""
                    scope.launch {
                        HendoEngine.clearRepairMarkers(assetsDir, dataDir)
                        result.success(null)
                    }
                }

                "patchDocumentFiles" -> {
                    val assetsDir  = call.argument<String>("assetsDir") ?: return@setMethodCallHandler result.success(false)
                    val fromSkinId = call.argument<Int>("fromSkinId") ?: return@setMethodCallHandler result.success(false)
                    val toSkinId   = call.argument<Int>("toSkinId") ?: return@setMethodCallHandler result.success(false)
                    scope.launch {
                        val ok = DocumentPatcher.patchDocumentFiles(assetsDir, fromSkinId, toSkinId)
                        result.success(ok)
                    }
                }

                else -> result.notImplemented()
            }
        }

        // ── Lifecycle event channel ──────────────────────────────────
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.hendo.injector/lifecycle"
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(args: Any?, sink: EventChannel.EventSink?) {
                lifecycleSink = sink
            }
            override fun onCancel(args: Any?) {
                lifecycleSink = null
            }
        })
    }

    override fun onResume() {
        super.onResume()
        lifecycleSink?.success("resume")
    }
}
