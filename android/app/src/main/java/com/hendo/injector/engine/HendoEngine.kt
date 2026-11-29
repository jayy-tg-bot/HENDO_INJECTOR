package com.hendo.injector.engine

import android.content.Context
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.OkHttpClient
import okhttp3.Request
import rikka.shizuku.Shizuku
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.TimeUnit
import java.util.zip.ZipFile

object HendoEngine {

    private val http = OkHttpClient.Builder()
        .connectTimeout(30, TimeUnit.SECONDS)
        .readTimeout(5, TimeUnit.MINUTES)
        .writeTimeout(5, TimeUnit.MINUTES)
        .followRedirects(true)
        .build()

    // ── Shizuku ──────────────────────────────────────────────────────────────

    fun shizukuState(): String {
        return try {
            when {
                !Shizuku.pingBinder() -> "unavailable"
                Shizuku.checkSelfPermission() == android.content.pm.PackageManager.PERMISSION_GRANTED -> "bound"
                else -> "no_permission"
            }
        } catch (e: Exception) {
            "unavailable"
        }
    }

    fun requestShizukuPermission() {
        try {
            if (Shizuku.pingBinder()) {
                Shizuku.requestPermission(1001)
            }
        } catch (e: Exception) {
            // ignore
        }
    }

    // ── Game detection ────────────────────────────────────────────────────────

    fun findGame(context: Context): Map<String, String>? {
        val packages = listOf("com.mobile.legends", "com.mobilelegends.mi")
        val pm = context.packageManager

        for (pkg in packages) {
            try {
                pm.getPackageInfo(pkg, 0)
                val assetsDir = "/storage/emulated/0/Android/data/$pkg/files/dragon2017/assets"
                val dataDir = "/storage/emulated/0/Android/data/$pkg/files/dragon2017"
                if (File(assetsDir).exists()) {
                    return mapOf(
                        "packageName" to pkg,
                        "assetsDir" to assetsDir,
                        "dataDir" to dataDir
                    )
                }
                // Also try the obb path
                val obbAssets = "/storage/emulated/0/Android/obb/$pkg/files/dragon2017/assets"
                if (File(obbAssets).exists()) {
                    return mapOf(
                        "packageName" to pkg,
                        "assetsDir" to obbAssets,
                        "dataDir" to "/storage/emulated/0/Android/obb/$pkg/files/dragon2017"
                    )
                }
            } catch (e: Exception) {
                // Package not installed
            }
        }
        return null
    }

    fun storageGranted(context: Context): Boolean {
        return if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.R) {
            android.os.Environment.isExternalStorageManager()
        } else {
            android.content.pm.PackageManager.PERMISSION_GRANTED ==
                androidx.core.content.ContextCompat.checkSelfPermission(
                    context,
                    android.Manifest.permission.WRITE_EXTERNAL_STORAGE
                )
        }
    }

    // ── Download ──────────────────────────────────────────────────────────────

    suspend fun downloadFile(url: String, destPath: String): Boolean = withContext(Dispatchers.IO) {
        try {
            val dest = File(destPath)
            dest.parentFile?.mkdirs()

            val req = Request.Builder().url(url).build()
            val resp = http.newCall(req).execute()

            if (!resp.isSuccessful) return@withContext false

            val body = resp.body ?: return@withContext false
            FileOutputStream(dest).use { out ->
                body.byteStream().use { input ->
                    input.copyTo(out)
                }
            }
            dest.exists() && dest.length() > 0
        } catch (e: Exception) {
            android.util.Log.e("HendoEngine", "downloadFile error: ${e.message}")
            false
        }
    }

    // ── Unzip ─────────────────────────────────────────────────────────────────

    suspend fun unzip(sourcePath: String, targetDir: String): Boolean = withContext(Dispatchers.IO) {
        try {
            val target = File(targetDir)
            target.mkdirs()

            ZipFile(sourcePath).use { zip ->
                val entries = zip.entries()
                while (entries.hasMoreElements()) {
                    val entry = entries.nextElement()
                    val outFile = File(target, entry.name)

                    if (entry.isDirectory) {
                        outFile.mkdirs()
                    } else {
                        outFile.parentFile?.mkdirs()
                        zip.getInputStream(entry).use { input ->
                            FileOutputStream(outFile).use { output ->
                                input.copyTo(output)
                            }
                        }
                    }
                }
            }
            true
        } catch (e: Exception) {
            android.util.Log.e("HendoEngine", "unzip error: ${e.message}")
            false
        }
    }

    // ── List zip entries ──────────────────────────────────────────────────────

    suspend fun listZipEntries(path: String): List<List<Any>> = withContext(Dispatchers.IO) {
        val result = mutableListOf<List<Any>>()
        try {
            ZipFile(path).use { zip ->
                val entries = zip.entries()
                while (entries.hasMoreElements()) {
                    val e = entries.nextElement()
                    if (!e.isDirectory) {
                        result.add(listOf(e.name, e.size))
                    }
                }
            }
        } catch (e: Exception) {
            // ignore
        }
        result
    }

    // ── Delete files ──────────────────────────────────────────────────────────

    suspend fun deleteFiles(paths: List<String>): Boolean = withContext(Dispatchers.IO) {
        var allOk = true
        for (path in paths) {
            val f = File(path)
            if (f.exists() && !f.delete()) allOk = false
        }
        allOk
    }

    suspend fun deleteFolder(path: String): Boolean = withContext(Dispatchers.IO) {
        File(path).deleteRecursively()
    }

    // ── Repair markers ────────────────────────────────────────────────────────

    suspend fun clearRepairMarkers(assetsDir: String, dataDir: String) = withContext(Dispatchers.IO) {
        // Remove files that trigger MLBB resource re-download
        val markerNames = listOf(
            "repair_marker",
            ".repair_marker",
            "resource_check",
            "verify_manifest"
        )
        for (dir in listOf(assetsDir, dataDir)) {
            for (name in markerNames) {
                File(dir, name).delete()
            }
        }
        // Also clear any .tmp files
        File(assetsDir).listFiles()?.forEach { f ->
            if (f.name.endsWith(".tmp")) f.delete()
        }
    }
}
