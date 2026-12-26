package com.mustafakaankocak.lifeos

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.graphics.Bitmap
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.Message
import android.os.Messenger
import android.os.RemoteException
import com.google.mlkit.vision.text.Text
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * L2-065: `lifeos.image.text`, the same channel as on the iPhone. This side
 * only opens the photo ([ImageTextPhoto]) and hands its pixels to
 * [ImageTextService], which reads them in a process without network; the library
 * is never called here. Deleting the photo stays with Dart.
 */
class ImageTextBridge(private val context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "lifeos.image.text")
    private val open = mutableSetOf<Reading>()
    private val opener = Executors.newSingleThreadExecutor()

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "readText" -> read(call, result)
                "cancel" -> {
                    stopAll()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun detach() {
        channel.setMethodCallHandler(null)
        stopAll()
        opener.shutdown()
    }

    /** The screen is gone: the reading process ends with its last connection. */
    private fun stopAll() = open.toList().forEach { it.fail() }

    private fun read(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path == null) {
            result.error("invalid_arguments", null, null)
            return
        }
        val part = call.argument<Map<String, Double>>("crop")
        val crop = part?.let { p ->
            listOf("left", "top", "width", "height").mapNotNull { p[it] }.toDoubleArray()
        }
        if (crop != null && crop.size != 4) {
            result.error("invalid_arguments", null, null)
            return
        }
        Reading(path, crop, result).also { open.add(it) }.start()
    }

    /** One photo, one connection, one answer; everything here runs on the main thread. */
    private inner class Reading(
        private val path: String,
        private val crop: DoubleArray?,
        private val result: MethodChannel.Result,
    ) : ServiceConnection {
        private var answered = false
        private var bound = false
        private var pixels: Bitmap? = null
        private val answers = object : Handler(Looper.getMainLooper()) {
            override fun handleMessage(msg: Message) = when (msg.what) {
                ImageTextService.LINES -> finish {
                    result.success(msg.data.getStringArrayList(ImageTextService.TEXT) ?: listOf<String>())
                }
                ImageTextService.UNAVAILABLE -> finish { result.error("unavailable", null, null) }
                else -> fail()
            }
        }

        fun start() {
            answers.postDelayed({ fail() }, LONGEST_WAIT_MS)
            opener.execute {
                val image = try {
                    ImageTextPhoto.open(path, crop)
                } catch (e: Throwable) { // also a photo too large for the memory
                    null
                }
                answers.post { if (image == null) fail() else connect(image) }
            }
        }

        private fun connect(image: Bitmap) {
            if (answered) {
                image.recycle()
                return
            }
            pixels = image
            bound = true
            val started = try {
                context.bindService(Intent(context, ImageTextService::class.java), this, Context.BIND_AUTO_CREATE)
            } catch (e: SecurityException) {
                false
            }
            if (!started) fail()
        }

        override fun onServiceConnected(name: ComponentName?, service: IBinder?) {
            if (answered) return
            val message = Message.obtain(null, ImageTextService.READ)
            message.replyTo = Messenger(answers)
            message.data = Bundle().apply {
                putParcelable(ImageTextService.PIXELS, pixels)
            }
            try {
                Messenger(service).send(message)
            } catch (e: RemoteException) {
                fail()
            }
        }

        // The reading process ended before it answered.
        override fun onServiceDisconnected(name: ComponentName?) = fail()

        override fun onBindingDied(name: ComponentName?) = fail()

        fun fail() = finish { result.error("read_failed", null, null) }

        private fun finish(tell: () -> Unit) {
            if (answered) return
            answered = true
            open.remove(this)
            answers.removeCallbacksAndMessages(null)
            // Also after a refused bind: Android asks for it, and the reading
            // process ends with its last connection.
            if (bound) try {
                context.unbindService(this)
            } catch (e: IllegalArgumentException) {
                // Never bound: there is nothing to let go.
            }
            pixels?.recycle()
            pixels = null
            tell()
        }
    }

    private companion object {
        const val LONGEST_WAIT_MS = 30_000L
    }
}

/**
 * The library may give the columns of one line as blocks of their own ("TOTAL"
 * on the left, "245.90" on the right). Lines at the same height become one
 * row, top to bottom, left to right.
 */
internal fun textRows(lines: List<Text.Line>): List<String> {
    val boxed = lines.filter { it.boundingBox != null }
        .sortedWith(compareBy({ it.boundingBox!!.centerY() }, { it.boundingBox!!.left }))
    val rows = mutableListOf<MutableList<Text.Line>>()
    for (line in boxed) {
        val box = line.boundingBox!!
        val row = rows.lastOrNull()
        val anchor = row?.first()?.boundingBox
        if (row != null && anchor != null &&
            kotlin.math.abs(anchor.centerY() - box.centerY()) < minOf(anchor.height(), box.height()) / 2
        ) {
            row.add(line)
        } else {
            rows.add(mutableListOf(line))
        }
    }
    return rows.map { row -> row.sortedBy { it.boundingBox!!.left }.joinToString(" ") { it.text } } +
        lines.filter { it.boundingBox == null }.map { it.text }
}
