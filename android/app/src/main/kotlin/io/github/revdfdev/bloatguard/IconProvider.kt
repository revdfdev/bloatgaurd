package io.github.revdfdev.bloatguard

import android.content.ContentProvider
import android.content.ContentValues
import android.content.pm.PackageManager
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.ParcelFileDescriptor
import java.io.ByteArrayOutputStream
import java.io.FileNotFoundException
import java.io.FileOutputStream

/**
 * Read-only provider gated by android.permission.DUMP so Desktop ADB (shell uid 2000)
 * can stream real app icons via `adb exec-out content read --uri content://com.example.bloatguard.icons/<pkg>`.
 */
class IconProvider : ContentProvider() {
    override fun onCreate(): Boolean = true

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        val pkg = uri.lastPathSegment
            ?: throw FileNotFoundException("Missing package name")
        val ctx = context ?: throw FileNotFoundException("No context")
        val pm = ctx.packageManager
        val flags = PackageManager.MATCH_DISABLED_COMPONENTS or
            PackageManager.MATCH_UNINSTALLED_PACKAGES
        val png = try {
            val info = pm.getApplicationInfo(pkg, flags)
            drawableToPng(pm.getApplicationIcon(info))
        } catch (_: Throwable) {
            throw FileNotFoundException("Icon unavailable for $pkg")
        }

        val pipe = ParcelFileDescriptor.createPipe()
        Thread {
            try {
                FileOutputStream(pipe[1].fileDescriptor).use { out ->
                    out.write(png)
                    out.flush()
                }
            } catch (_: Throwable) {
                // Pipe closed by reader.
            } finally {
                try {
                    pipe[1].close()
                } catch (_: Throwable) {
                }
            }
        }.apply { isDaemon = true }.start()
        return pipe[0]
    }

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val size = 72
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
            stream.toByteArray()
        }
    }

    override fun query(
        uri: Uri,
        projection: Array<out String>?,
        selection: String?,
        selectionArgs: Array<out String>?,
        sortOrder: String?,
    ): Cursor? = null

    override fun getType(uri: Uri): String = "image/png"
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?): Int = 0
    override fun update(
        uri: Uri,
        values: ContentValues?,
        selection: String?,
        selectionArgs: Array<out String>?,
    ): Int = 0
}
