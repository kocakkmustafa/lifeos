package com.mustafakaankocak.lifeos

import android.app.Service
import android.content.Intent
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

/**
 * L2-065: reads the text of one photo (a picked one or a receipt) in a process of its own that has
 * no network. The manifest marks this service `isolatedProcess`: Android gives
 * that process none of the app's permissions (INTERNET among them) and none of
 * the app's files. Nothing of the photo or its text can leave the phone from
 * here, and nothing is loaded later: the reader ([TextReader]) comes with the app.
 *
 * The photo arrives as pixels ([ImageTextPhoto]), without its file, path, place
 * or time, and only the lines go back. When the last reading is over the process ends, with everything it
 * held in memory.
 */
class ImageTextService : Service() {
    private val worker = HandlerThread("image-text")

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
            val lines = try {
                TextReader(assets).lines(image, languages())
            } catch (e: TextReader.Unavailable) {
                answer(answerTo, UNAVAILABLE)
                return
            } catch (e: Throwable) { // also a photo too large for the memory
                answer(answerTo, FAILED)
                return
            } finally {
                image.recycle()
            }
            answer(answerTo, LINES, lines)
        }
    }

    private fun languages(): List<String> {
        val chosen = resources.configuration.locales
        return List(chosen.size()) { chosen[it].toLanguageTag() }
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
