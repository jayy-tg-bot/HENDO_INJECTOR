package com.hendo.injector.engine

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * DocumentPatcher: patches Document.unity3d and AllLanguage_*.unity3d to swap
 * the skin name and tag entries so the in-game HUD shows the injected skin's
 * name and rarity, not the original skin that was replaced.
 *
 * MLBB stores skin metadata inside a binary table whose start is marked by the
 * magic string "$mulonggame_table_1\0". Up to 4MB after that marker we scan for
 * 4-byte little-endian integers matching fromSkinId and replace them with
 * toSkinId.
 */
object DocumentPatcher {

    private val MARKER = "\$mulonggame_table_1\u0000".toByteArray(Charsets.UTF_8)

    suspend fun patchDocumentFiles(
        assetsDir: String,
        fromSkinId: Int,
        toSkinId: Int
    ): Boolean = withContext(Dispatchers.IO) {
        if (fromSkinId == toSkinId) return@withContext true

        var patched = false

        // ── 1. Document.unity3d ───────────────────────────────────────
        val documentFile = File(assetsDir, "Document.unity3d")
        if (documentFile.exists()) {
            val ok = patchFile(documentFile, fromSkinId, toSkinId)
            if (ok) patched = true
            android.util.Log.d("DocumentPatcher", "Document.unity3d patch=$ok")
        }

        // ── 2. AllLanguage_*.unity3d ──────────────────────────────────
        File(assetsDir).listFiles()?.forEach { f ->
            if (f.name.startsWith("AllLanguage_") && f.name.endsWith(".unity3d")) {
                val ok = patchFile(f, fromSkinId, toSkinId)
                if (ok) patched = true
                android.util.Log.d("DocumentPatcher", "${f.name} patch=$ok")
            }
        }

        patched
    }

    private fun patchFile(file: File, fromId: Int, toId: Int): Boolean {
        return try {
            val data = file.readBytes()
            val changed = patchSkinIdInBinary(data, fromId, toId)
            if (changed) {
                file.writeBytes(data)
                true
            } else {
                false
            }
        } catch (e: Exception) {
            android.util.Log.e("DocumentPatcher", "patchFile ${file.name}: ${e.message}")
            false
        }
    }

    /**
     * Finds the [MARKER] in [data], then scans up to 4MB after it looking for
     * [fromId] as a 4-byte little-endian integer, replacing each occurrence
     * with [toId]. Returns true if at least one replacement was made.
     */
    fun patchSkinIdInBinary(data: ByteArray, fromId: Int, toId: Int): Boolean {
        // Find marker
        val markerPos = indexOfSequence(data, MARKER)
        if (markerPos < 0) {
            android.util.Log.w("DocumentPatcher", "Marker not found in binary")
            return false
        }

        val start = markerPos + MARKER.size
        val end = minOf(start + 4 * 1024 * 1024, data.size - 4) // scan up to 4 MB

        val fromBytes = ByteBuffer.allocate(4)
            .order(ByteOrder.LITTLE_ENDIAN)
            .putInt(fromId)
            .array()
        val toBytes = ByteBuffer.allocate(4)
            .order(ByteOrder.LITTLE_ENDIAN)
            .putInt(toId)
            .array()

        var replacements = 0
        var i = start
        while (i <= end) {
            if (data[i] == fromBytes[0] &&
                data[i + 1] == fromBytes[1] &&
                data[i + 2] == fromBytes[2] &&
                data[i + 3] == fromBytes[3]
            ) {
                data[i]     = toBytes[0]
                data[i + 1] = toBytes[1]
                data[i + 2] = toBytes[2]
                data[i + 3] = toBytes[3]
                replacements++
                i += 4 // skip past this match
            } else {
                i++
            }
        }

        android.util.Log.d("DocumentPatcher", "Replacements: $replacements (from=$fromId to=$toId)")
        return replacements > 0
    }

    private fun indexOfSequence(data: ByteArray, sequence: ByteArray): Int {
        if (sequence.isEmpty() || data.size < sequence.size) return -1
        outer@ for (i in 0..data.size - sequence.size) {
            for (j in sequence.indices) {
                if (data[i + j] != sequence[j]) continue@outer
            }
            return i
        }
        return -1
    }
}
