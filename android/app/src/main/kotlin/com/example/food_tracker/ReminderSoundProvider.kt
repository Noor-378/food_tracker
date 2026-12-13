package com.example.food_tracker

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import java.io.File
import java.io.FileNotFoundException

class ReminderSoundProvider : ContentProvider() {

    companion object {
        private const val SEGMENT = "sounds"
        private val SAFE_NAME = Regex("^sound_[0-9]+(\\.[a-z0-9]{1,8})?$")

        fun authority(context: Context) = "${context.packageName}.reminder_sounds"

        fun directory(context: Context): File = File(context.filesDir, "reminder_sounds").apply { mkdirs() }

        fun uriFor(context: Context, file: File): Uri =
            Uri.Builder().scheme("content").authority(authority(context)).appendPath(SEGMENT).appendPath(file.name).build()

        fun fileFor(context: Context, uri: Uri): File? {
            if (uri.scheme != "content" || uri.authority != authority(context)) return null
            val segments = uri.pathSegments
            if (segments.size != 2 || segments[0] != SEGMENT) return null
            val name = segments[1]
            if (!SAFE_NAME.matches(name)) return null
            return File(directory(context), name)
        }

        fun mimeFor(name: String): String =
            MimeTypeMap.getSingleton().getMimeTypeFromExtension(name.substringAfterLast('.', "").lowercase()) ?: "audio/*"
    }

    override fun onCreate(): Boolean = true

    private fun resolve(uri: Uri): File {
        val context = context ?: throw FileNotFoundException(uri.toString())
        val file = fileFor(context, uri) ?: throw FileNotFoundException(uri.toString())
        if (!file.isFile) throw FileNotFoundException(uri.toString())
        return file
    }

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        if (mode != "r") throw SecurityException("Read only")
        return ParcelFileDescriptor.open(resolve(uri), ParcelFileDescriptor.MODE_READ_ONLY)
    }

    override fun getType(uri: Uri): String? = runCatching { mimeFor(resolve(uri).name) }.getOrNull()

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor {
        val file = resolve(uri)
        val columns = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        val cursor = MatrixCursor(columns)
        cursor.addRow(columns.map { column ->
            when (column) {
                OpenableColumns.DISPLAY_NAME -> file.name
                OpenableColumns.SIZE -> file.length()
                else -> null
            }
        })
        return cursor
    }

    override fun insert(uri: Uri, values: ContentValues?): Uri? = throw UnsupportedOperationException()

    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException()

    override fun update(uri: Uri, values: ContentValues?, selection: String?, selectionArgs: Array<out String>?): Int =
        throw UnsupportedOperationException()
}
