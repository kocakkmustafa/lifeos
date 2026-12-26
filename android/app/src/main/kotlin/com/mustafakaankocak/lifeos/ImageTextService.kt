package com.mustafakaankocak.lifeos

import android.app.Service
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.os.Message
import android.os.Messenger
import android.os.ParcelFileDescriptor
import android.os.Process
import android.os.RemoteException
import android.system.Os
import android.system.OsConstants
import com.google.mlkit.common.MlKit
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

/**
 * L2-065: reads the text of one picked photo in a process of its own that has
 * no network. The manifest marks this service `isolatedProcess`: Android gives
 * that process none of the app's permissions (INTERNET among them) and none of
 * the app's files. Nothing of the photo or its text can leave the phone from
 * here, and nothing is loaded later: the model comes with the app.
 *
 * The photo arrives as an open file handle, not as a path, and only the lines
 * go back. When the last reading is over the process ends, with everything it
 * held in memory.
 */
class ImageTextService : Service() {
    private val worker = HandlerThread("image-text")
    private var started = false

    override fun onBind(intent: Intent?): IBinder {
        worker.start()
        return Messenger(Requests(worker.looper)).binder
    }

    override fun onDestroy() {
        super.onDestroy()
        // Nothing of the photo stays in the memory of a cached process.
        Process.killProcess(Process.myPid())
    }

    private inner class Requests(looper: Looper) : Handler(looper) {
        override fun handleMessage(msg: Message) {
            if (msg.what != READ) return
            val answerTo = msg.replyTo ?: return
            val data = msg.data
            data.classLoader = ParcelFileDescriptor::class.java.classLoader
            @Suppress("DEPRECATION") // the typed getter needs API 33
            val photo = data.getParcelable<ParcelFileDescriptor>(PHOTO)
            val crop = data.getDoubleArray(CROP)
            if (photo == null) {
                answer(answerTo, FAILED)
                return
            }
            // Throwable: a missing native library is an Error, not an
            // Exception, and must reach the person as "not available".
            val image = try {
                photo.use { cut(upright(it), crop) }
            } catch (e: Throwable) {
                answer(answerTo, FAILED)
                return
            }
            try {
                read(image, answerTo)
            } catch (e: Throwable) {
                image.recycle()
                answer(answerTo, UNAVAILABLE)
            }
        }
    }

    private fun read(image: Bitmap, answerTo: Messenger) {
        if (!started) {
            // The app's start-up providers do not run in an isolated process.
            MlKit.initialize(this)
            started = true
        }
        val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        recognizer.process(InputImage.fromBitmap(image, 0))
            .addOnSuccessListener { text ->
                answer(answerTo, LINES, textRows(text.textBlocks.flatMap { it.lines }))
            }
            .addOnFailureListener { answer(answerTo, FAILED) }
            .addOnCompleteListener {
                recognizer.close()
                image.recycle()
            }
    }

    private fun answer(to: Messenger, what: Int, lines: List<String>? = null) {
        val message = Message.obtain(null, what)
        if (lines != null) {
            message.data = Bundle().apply { putStringArrayList(TEXT, ArrayList(lines)) }
        }
        try {
            to.send(message)
        } catch (e: RemoteException) {
            // The app is gone or no longer waits: nobody is left to tell.
        }
    }

    /**
     * The photo as the person sees it (its EXIF orientation applied), its
     * longer side at most [LONGEST_SIDE] so that a large photo fits in memory.
     */
    private fun upright(photo: ParcelFileDescriptor): Bitmap {
        val file = photo.fileDescriptor
        val turn = Matrix().apply {
            when (ExifInterface(file).getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)) {
                ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> postScale(-1f, 1f)
                ExifInterface.ORIENTATION_ROTATE_180 -> postRotate(180f)
                ExifInterface.ORIENTATION_FLIP_VERTICAL -> postScale(1f, -1f)
                ExifInterface.ORIENTATION_TRANSPOSE -> { postRotate(90f); postScale(-1f, 1f) }
                ExifInterface.ORIENTATION_ROTATE_90 -> postRotate(90f)
                ExifInterface.ORIENTATION_TRANSVERSE -> { postRotate(270f); postScale(-1f, 1f) }
                ExifInterface.ORIENTATION_ROTATE_270 -> postRotate(270f)
            }
        }
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        Os.lseek(file, 0, OsConstants.SEEK_SET)
        BitmapFactory.decodeFileDescriptor(file, null, options)
        var sample = 1
        while (maxOf(options.outWidth, options.outHeight) / sample > LONGEST_SIDE) sample *= 2
        options.inJustDecodeBounds = false
        options.inSampleSize = sample
        Os.lseek(file, 0, OsConstants.SEEK_SET)
        val raw = requireNotNull(BitmapFactory.decodeFileDescriptor(file, null, options))
        return Bitmap.createBitmap(raw, 0, 0, raw.width, raw.height, turn, true)
    }

    /** The part [crop] (left, top, width, height in fractions), or the whole photo. */
    private fun cut(image: Bitmap, crop: DoubleArray?): Bitmap {
        if (crop == null) return image
        val left = (crop[0] * image.width).toInt().coerceIn(0, image.width - 1)
        val top = (crop[1] * image.height).toInt().coerceIn(0, image.height - 1)
        val width = (crop[2] * image.width).toInt().coerceIn(1, image.width - left)
        val height = (crop[3] * image.height).toInt().coerceIn(1, image.height - top)
        return Bitmap.createBitmap(image, left, top, width, height)
    }

    companion object {
        const val READ = 1
        const val LINES = 2
        const val FAILED = 3
        const val UNAVAILABLE = 4
        const val PHOTO = "photo"
        const val CROP = "crop"
        const val TEXT = "lines"
        private const val LONGEST_SIDE = 4096
    }
}
