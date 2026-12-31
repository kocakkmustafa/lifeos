package com.mustafakaankocak.lifeos

import org.junit.Assert.assertEquals
import org.junit.Test

/** L2-065: which language data reads a picture, and what counts as a line. */
class TextReaderTest {
    @Test
    fun `the first language of the phone that has data reads`() {
        assertEquals("tur", TextReader.modelFor(listOf("tr-TR", "en-US")))
        assertEquals("deu", TextReader.modelFor(listOf("de-AT")))
        assertEquals("por", TextReader.modelFor(listOf("ja-JP", "pt-BR", "en-US")))
    }

    @Test
    fun `English gives way to a language further down that has more letters`() {
        assertEquals("tur", TextReader.modelFor(listOf("en-US", "tr-TR")))
        assertEquals("eng", TextReader.modelFor(listOf("en-GB", "ja-JP")))
    }

    @Test
    fun `Indonesian is found under its old and its new code`() {
        assertEquals("ind", TextReader.modelFor(listOf("in-ID")))
        assertEquals("ind", TextReader.modelFor(listOf("id-ID")))
    }

    @Test
    fun `a phone without a known language reads with the English data`() {
        assertEquals("eng", TextReader.modelFor(listOf("ja-JP", "ar-EG")))
        assertEquals("eng", TextReader.modelFor(emptyList()))
    }

    @Test
    fun `empty lines are left out and the order stays`() {
        assertEquals(listOf("TOPLAM 245,90 TL", "TEŞEKKÜRLER"), TextReader.linesOf("\nTOPLAM 245,90 TL \n\n TEŞEKKÜRLER\n\n"))
        assertEquals(emptyList<String>(), TextReader.linesOf(" \n\n"))
    }
}
