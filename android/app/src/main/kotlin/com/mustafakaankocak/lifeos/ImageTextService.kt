package com.mustafakaankocak.lifeos

import android.app.Service
import android.content.Context
import android.content.ContextWrapper
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.os.Bundle
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.os.Message
import android.os.Messenger
import android.os.Process
import android.os.RemoteException
import com.google.mlkit.common.MlKit
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.latin.TextRecognizerOptions

/**
 * L2-065: reads the text of one picked photo in a process of its own that has
 * no network. The manifest marks this service `isolatedProcess`: Android gives
 * that process none of the app's permissions (INTERNET among them) and none of
 * the app's files. Nothing of the photo or its text can leave the phone from
 * here, and nothing is loaded later: the model comes with the app.
 *
 * The photo arrives as pixels ([ImageTextPhoto]), without its file, path, place
 * or time, and only the lines go back. When the last reading is over the process ends, with everything it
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
            data.classLoader = Bitmap::class.java.classLoader
            @Suppress("DEPRECATION") // the typed getter needs API 33
            val image = data.getParcelable<Bitmap>(PIXELS)
            if (image == null) {
                answer(answerTo, FAILED)
                return
            }
            // Only a reader that does not start is "not available"; a photo
            // that does not work out is "failed" and may be tried again.
            // Throwable: a missing native library is an Error.
            val recognizer = try {
                recognizer()
            } catch (e: OutOfMemoryError) {
                answer(answerTo, FAILED)
                return
            } catch (e: Throwable) {
                answer(answerTo, UNAVAILABLE)
                return
            }
            try {
                read(recognizer, image, answerTo)
            } catch (e: Throwable) {
                answer(answerTo, FAILED)
            }
        }
    }

    private fun recognizer(): TextRecognizer {
        if (!started) {
            // The app's start-up providers do not run in an isolated process.
            MlKit.initialize(InMemoryContext(this))
            started = true
        }
        return TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
    }

    private fun read(recognizer: TextRecognizer, image: Bitmap, answerTo: Messenger) {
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

    companion object {
        const val READ = 1
        const val LINES = 2
        const val FAILED = 3
        const val UNAVAILABLE = 4
        const val PIXELS = "pixels"
        const val TEXT = "lines"
    }
}

/**
 * An isolated process has no folder of its own, so Android refuses it a
 * preferences file. What the library keeps there is held in memory instead and
 * is gone with the process.
 */
private class InMemoryContext(base: Context) : ContextWrapper(base) {
    private val stores = mutableMapOf<String, SharedPreferences>()

    override fun getApplicationContext(): Context = this

    override fun getSharedPreferences(name: String, mode: Int): SharedPreferences =
        synchronized(stores) { stores.getOrPut(name) { InMemoryPreferences() } }
}

private class InMemoryPreferences : SharedPreferences {
    private val values = java.util.concurrent.ConcurrentHashMap<String, Any>()

    override fun getAll(): Map<String, *> = HashMap(values)
    override fun contains(key: String) = values.containsKey(key)
    override fun getString(key: String, or: String?) = values[key] as String? ?: or
    override fun getInt(key: String, or: Int) = values[key] as Int? ?: or
    override fun getLong(key: String, or: Long) = values[key] as Long? ?: or
    override fun getFloat(key: String, or: Float) = values[key] as Float? ?: or
    override fun getBoolean(key: String, or: Boolean) = values[key] as Boolean? ?: or

    // Only putStringSet below writes a set, and always one of strings.
    @Suppress("UNCHECKED_CAST")
    override fun getStringSet(key: String, or: Set<String>?) = values[key] as Set<String>? ?: or

    override fun edit(): SharedPreferences.Editor = Edit()

    // Nothing in this process waits for a change.
    override fun registerOnSharedPreferenceChangeListener(
        l: SharedPreferences.OnSharedPreferenceChangeListener?,
    ) = Unit

    override fun unregisterOnSharedPreferenceChangeListener(
        l: SharedPreferences.OnSharedPreferenceChangeListener?,
    ) = Unit

    private inner class Edit : SharedPreferences.Editor {
        private val changes = mutableMapOf<String, Any?>()
        private var empty = false

        private fun put(key: String, value: Any?) = apply { changes[key] = value }

        override fun putString(key: String, value: String?) = put(key, value)
        override fun putStringSet(key: String, value: Set<String>?) = put(key, value?.toSet())
        override fun putInt(key: String, value: Int) = put(key, value)
        override fun putLong(key: String, value: Long) = put(key, value)
        override fun putFloat(key: String, value: Float) = put(key, value)
        override fun putBoolean(key: String, value: Boolean) = put(key, value)
        override fun remove(key: String) = put(key, null)
        override fun clear() = apply { empty = true }
        override fun apply() {
            commit()
        }

        override fun commit(): Boolean {
            if (empty) values.clear()
            for ((key, value) in changes) if (value == null) values.remove(key) else values[key] = value
            return true
        }
    }
}
