package com.mustafakaankocak.lifeos

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.BitmapRegionDecoder
import android.graphics.Matrix
import android.graphics.Rect
import android.graphics.RectF
import android.media.ExifInterface
import android.system.Os
import android.system.OsConstants
import java.io.FileDescriptor
import java.io.FileInputStream

/**
 * L2-065: a picked photo as pixels. It is opened in the app's own process,
 * because Android decodes HEIC with a system service that an isolated process
 * cannot reach.
 */
internal object ImageTextPhoto {
    private const val LONGEST_SIDE = 4096
    private const val SHORTEST_SIDE = 64

    /**
     * The photo at [path] as the person sees it (its EXIF orientation applied),
     * or the part [crop] of it (left, top, width, height in fractions). A part is
     * cut from the full photo first and made smaller after, so small letters stay
     * readable. The file is opened once, here: Android's own opening by path
     * writes the path to the system log when the photo is gone.
     */
    fun open(path: String, crop: DoubleArray?): Bitmap =
        FileInputStream(path).use { read(it.fd, crop) }

    private fun read(file: FileDescriptor, crop: DoubleArray?): Bitmap {
        val turn = turn(file)
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        decode(file, bounds)
        require(bounds.outWidth > 0 && bounds.outHeight > 0)
        val part = part(bounds.outWidth, bounds.outHeight, turn, crop)
        val raw = (if (crop == null) null else region(file, part)) ?: cutAfter(file, part, bounds)
        val upright = Bitmap.createBitmap(raw, 0, 0, raw.width, raw.height, turn, true)
        if (upright !== raw) raw.recycle()
        return largeEnough(upright)
    }

    /** From the start of the file: every reader leaves it somewhere else. */
    private fun fromStart(file: FileDescriptor): FileDescriptor {
        Os.lseek(file, 0, OsConstants.SEEK_SET)
        return file
    }

    private fun decode(file: FileDescriptor, options: BitmapFactory.Options): Bitmap? =
        BitmapFactory.decodeFileDescriptor(fromStart(file), null, options)

    private fun turn(file: FileDescriptor): Matrix = Matrix().apply {
        val orientation = try {
            ExifInterface(fromStart(file)).getAttributeInt(ExifInterface.TAG_ORIENTATION, 1)
        } catch (e: java.io.IOException) {
            1 // no readable EXIF: as it lies
        }
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> postScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> postRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> { postRotate(90f); postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_90 -> postRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> { postRotate(270f); postScale(-1f, 1f) }
            ExifInterface.ORIENTATION_ROTATE_270 -> postRotate(270f)
        }
    }

    /** [crop], given on the upright photo, as a part of the photo as it lies in the file. */
    private fun part(width: Int, height: Int, turn: Matrix, crop: DoubleArray?): Rect {
        val whole = Rect(0, 0, width, height)
        if (crop == null) return whole
        val upright = RectF(whole).also { turn.mapRect(it) }
        val marked = RectF(
            upright.left + (crop[0] * upright.width()).toFloat(),
            upright.top + (crop[1] * upright.height()).toFloat(),
            upright.left + ((crop[0] + crop[2]) * upright.width()).toFloat(),
            upright.top + ((crop[1] + crop[3]) * upright.height()).toFloat(),
        )
        Matrix().also { turn.invert(it) }.mapRect(marked)
        val part = Rect().also { marked.roundOut(it) }
        require(part.intersect(whole))
        return part
    }

    private fun sampleFor(longest: Int): Int {
        var sample = 1
        while (longest / sample > LONGEST_SIDE) sample *= 2
        return sample
    }

    /** Null when this kind of file cannot be opened in parts. */
    private fun region(file: FileDescriptor, part: Rect): Bitmap? = try {
        @Suppress("DEPRECATION") // the one without the flag needs API 31
        val decoder = BitmapRegionDecoder.newInstance(fromStart(file), false)
        try {
            decoder.decodeRegion(
                part,
                BitmapFactory.Options().apply {
                    inSampleSize = sampleFor(maxOf(part.width(), part.height()))
                },
            )
        } finally {
            decoder.recycle()
        }
    } catch (e: Exception) {
        null
    }

    private fun cutAfter(file: FileDescriptor, part: Rect, bounds: BitmapFactory.Options): Bitmap {
        val options = BitmapFactory.Options().apply {
            inSampleSize = sampleFor(maxOf(bounds.outWidth, bounds.outHeight))
        }
        val all = requireNotNull(decode(file, options))
        val x = all.width.toDouble() / bounds.outWidth
        val y = all.height.toDouble() / bounds.outHeight
        val left = (part.left * x).toInt().coerceIn(0, all.width - 1)
        val top = (part.top * y).toInt().coerceIn(0, all.height - 1)
        val cut = Bitmap.createBitmap(
            all,
            left,
            top,
            (part.width() * x).toInt().coerceIn(1, all.width - left),
            (part.height() * y).toInt().coerceIn(1, all.height - top),
        )
        if (cut !== all) all.recycle()
        return cut
    }

    /** The library refuses a very small picture; a small part is made larger. */
    private fun largeEnough(image: Bitmap): Bitmap {
        val shortest = minOf(image.width, image.height)
        if (shortest >= SHORTEST_SIDE) return image
        val times = (SHORTEST_SIDE + shortest - 1) / shortest
        val larger = Bitmap.createScaledBitmap(image, image.width * times, image.height * times, true)
        image.recycle()
        return larger
    }
}
