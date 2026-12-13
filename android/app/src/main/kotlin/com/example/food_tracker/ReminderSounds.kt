package com.example.food_tracker

import android.annotation.TargetApi
import android.content.ContentUris
import android.content.Context
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

class ReminderSounds(private val context: Context) : MethodChannel.MethodCallHandler {

    private var ringtone: Ringtone? = null

    private companion object {
        const val MAX_BYTES = 20L * 1024 * 1024
        val LEGACY_FOLDER = "${Environment.DIRECTORY_NOTIFICATIONS}/Food Tracker/"
        const val SYSTEM_UI = "com.android.systemui"
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "supported" -> result.success(true)
            "import" -> {
                val path = call.argument<String>("path")
                val name = call.argument<String>("name") ?: "sound"
                if (path == null) {
                    result.error("invalid", "Missing path", null)
                    return
                }
                runCatching { importSound(File(path), name) }
                    .onSuccess { result.success(it) }
                    .onFailure { result.error("import_failed", it.message, null) }
            }
            "delete" -> {
                call.argument<String>("uri")?.let { runCatching { delete(Uri.parse(it)) } }
                result.success(null)
            }
            "cleanup" -> {
                val keep = call.argument<List<String>>("keep") ?: emptyList()
                runCatching { cleanup(keep) }
                result.success(null)
            }
            "preview" -> {
                stop()
                val uri = call.argument<String>("uri")?.let(Uri::parse)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                ringtone = runCatching { RingtoneManager.getRingtone(context, uri) }.getOrNull()
                runCatching { ringtone?.play() }
                result.success(null)
            }
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    fun stop() {
        runCatching { ringtone?.stop() }
        ringtone = null
    }

    private fun importSound(source: File, originalName: String): String {
        if (!source.isFile) throw IllegalStateException("The audio file is missing")
        if (source.length() > MAX_BYTES) throw IllegalStateException("The audio file is too large")
        val extension = originalName.substringAfterLast('.', "").lowercase()
            .ifEmpty { source.extension.lowercase() }
            .filter { it.isLetterOrDigit() }
            .take(8)
        val directory = ReminderSoundProvider.directory(context)
        val target = File(directory, "sound_${System.currentTimeMillis()}${if (extension.isEmpty()) "" else ".$extension"}")
        try {
            source.inputStream().use { input -> target.outputStream().use { input.copyTo(it) } }
        } catch (error: Exception) {
            target.delete()
            throw error
        }
        val uri = ReminderSoundProvider.uriFor(context, target)
        grantToSystem(uri)
        return uri.toString()
    }

    private fun grantToSystem(uri: Uri) {
        runCatching {
            context.grantUriPermission(SYSTEM_UI, uri, android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
    }

    private fun delete(uri: Uri) {
        val own = ReminderSoundProvider.fileFor(context, uri)
        if (own != null) {
            runCatching { context.revokeUriPermission(uri, android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION) }
            own.delete()
            return
        }
        if (uri.authority == MediaStore.AUTHORITY) context.contentResolver.delete(uri, null, null)
    }

    private fun cleanup(keep: List<String>) {
        val kept = keep.map(Uri::parse)
        val keptFiles = kept.mapNotNull { ReminderSoundProvider.fileFor(context, it)?.name }.toSet()
        ReminderSoundProvider.directory(context).listFiles()?.forEach { file ->
            if (file.name in keptFiles) grantToSystem(ReminderSoundProvider.uriFor(context, file)) else file.delete()
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) cleanupLegacy(kept)
    }

    @TargetApi(Build.VERSION_CODES.Q)
    private fun cleanupLegacy(kept: List<Uri>) {
        val keepIds = kept.filter { it.authority == MediaStore.AUTHORITY }
            .mapNotNull { runCatching { ContentUris.parseId(it) }.getOrNull() }
            .toSet()
        val resolver = context.contentResolver
        val collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
        val selection = "${MediaStore.Audio.Media.RELATIVE_PATH} = ? AND ${MediaStore.Audio.Media.DISPLAY_NAME} LIKE ? AND ${MediaStore.Audio.Media.OWNER_PACKAGE_NAME} = ?"
        val args = arrayOf(LEGACY_FOLDER, "food_tracker_%", context.packageName)
        val stale = mutableListOf<Long>()
        resolver.query(collection, arrayOf(MediaStore.Audio.Media._ID), selection, args, null)?.use { cursor ->
            val column = cursor.getColumnIndexOrThrow(MediaStore.Audio.Media._ID)
            while (cursor.moveToNext()) {
                val id = cursor.getLong(column)
                if (id !in keepIds) stale.add(id)
            }
        }
        for (id in stale) {
            runCatching { resolver.delete(ContentUris.withAppendedId(collection, id), null, null) }
        }
    }
}
