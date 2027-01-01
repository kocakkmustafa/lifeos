package com.mustafakaankocak.lifeos

import android.content.res.AssetManager
import android.graphics.Bitmap
import java.nio.ByteBuffer

/**
 * L2-065: the open-source reader Tesseract. The library and its language data
 * come with the app; nothing is loaded later and nothing is sent. Called only
 * by [ImageTextService], in its process without network. One reading at a time.
 */
internal class TextReader(private val assets: AssetManager) {
    /** The phone has no library for the reader, or it did not start. */
    class Unavailable : Exception()

    /** The lines of [image], top to bottom. [languages]: the phone's, as tags, first choice first. */
    fun lines(image: Bitmap, languages: List<String>): List<String> {
        val model = modelFor(languages)
        val reader = try {
            System.loadLibrary("text_reader")
            open(data(model), model)
        } catch (e: UnsatisfiedLinkError) {
            throw Unavailable()
        }
        if (reader == 0L) throw Unavailable()
        try {
            val plain = if (image.config == Bitmap.Config.ARGB_8888) image else image.copy(Bitmap.Config.ARGB_8888, false)
            val text = checkNotNull(text(reader, plain))
            return linesOf(String(text, Charsets.UTF_8))
        } finally {
            close(reader)
        }
    }

    /** The reader takes the data from memory: the process that reads has no folder to unpack it to. */
    private fun data(model: String): ByteBuffer = assets.open("tessdata/$model.traineddata").use { file ->
        val bytes = file.readBytes()
        ByteBuffer.allocateDirect(bytes.size).apply { put(bytes) }
    }

    private external fun open(model: ByteBuffer, name: String): Long
    private external fun text(reader: Long, image: Bitmap): ByteArray?
    private external fun close(reader: Long)

    companion object {
        /** Language code of the phone to the name of the language data in `assets/tessdata`. */
        internal val MODELS = mapOf(
            "en" to "eng",
            "tr" to "tur",
            "de" to "deu",
            "es" to "spa",
            "fr" to "fra",
            "id" to "ind",
            "in" to "ind", // what older Android calls Indonesian
            "it" to "ita",
            "pl" to "pol",
            "pt" to "por",
        )

        /**
         * The first language of the phone that has data. English gives way to one further
         * down: every data set knows the English letters, the English one no others.
         */
        internal fun modelFor(languages: List<String>): String {
            val known = languages.mapNotNull { MODELS[it.substringBefore('-').lowercase()] }
            return known.firstOrNull { it != "eng" } ?: "eng"
        }

        internal fun linesOf(text: String): List<String> =
            text.lines().map { it.trim() }.filter { it.isNotEmpty() }
    }
}
