package com.mustafakaankocak.lifeos.wear

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class QuickIntentOutboxTest {
    private val t0 = 1_800_000_000_000L
    private var counter = 0
    private val nextId: () -> String = { "watch-intent-${++counter}" }

    @Test
    fun oneTapIsOneIdKeptUntilThePhoneAnswered() {
        val box = QuickIntentOutbox()
        val made = box.add("  buy bread  ", "tag-a", t0, nextId)!!
        assertEquals("buy bread", made.text)
        assertEquals(listOf(made.id), box.due(t0 + 1).map { it.id })
        assertEquals(PhoneAnswer.LATER, box.answer(made.id, null))
        assertEquals(PhoneAnswer.LATER, box.answer(made.id, "later"))
        assertEquals(listOf(made.id), box.due(t0 + 60_000).map { it.id })
        assertEquals(PhoneAnswer.DELIVERED, box.answer(made.id, "accepted"))
        assertTrue(box.pending.isEmpty())
    }

    @Test
    fun aRetryAfterALostAnswerIsADuplicateAndCountsAsDelivered() {
        val box = QuickIntentOutbox()
        val made = box.add("walk", "tag-a", t0, nextId)!!
        box.markSent(made.id, t0 + 5)
        assertEquals(PhoneAnswer.DELIVERED, box.answer(made.id, "duplicate"))
        assertTrue(box.pending.isEmpty())
    }

    @Test
    fun finalAnswersDropTheWords() {
        for (result in listOf("refused", "invalid", "notAllowed", "locked")) {
            val box = QuickIntentOutbox()
            val made = box.add("x y", "tag-a", t0, nextId)!!
            assertEquals(result, PhoneAnswer.FINAL, box.answer(made.id, result))
            assertTrue(result, box.due(t0 + 1).isEmpty())
        }
    }

    @Test
    fun retriesStopNineMinutesAfterTheFirstSend() {
        val box = QuickIntentOutbox()
        val made = box.add("tea", "tag-a", t0, nextId)!!
        box.markSent(made.id, t0 + 100)
        box.markSent(made.id, t0 + 300)
        assertEquals(t0 + 100, box.pending.single().firstSentAtMs)
        assertEquals(1, box.due(t0 + 100 + QuickIntentOutbox.RETRY_WINDOW_MS - 1).size)
        assertTrue(box.due(t0 + 100 + QuickIntentOutbox.RETRY_WINDOW_MS).isEmpty())
        assertTrue(QuickIntentOutbox.RETRY_WINDOW_MS < 10 * 60 * 1000L)
    }

    @Test
    fun laterFromThePhoneStartsTheClockAgain() {
        val box = QuickIntentOutbox()
        val made = box.add("milk", "tag-a", t0, nextId)!!
        box.markSent(made.id, t0 + 10)
        assertEquals(PhoneAnswer.LATER, box.answer(made.id, "later"))
        assertNull(box.pending.single().firstSentAtMs)
        assertEquals(1, box.due(t0 + 3_600_000L).size)
    }

    @Test
    fun afterTwoSendsLaterKeepsTheClock() {
        val box = QuickIntentOutbox()
        val made = box.add("eggs", "tag-a", t0, nextId)!!
        box.markSent(made.id, t0 + 10)
        box.markSent(made.id, t0 + 40)
        box.answer(made.id, "later")
        assertEquals(t0 + 10, box.pending.single().firstSentAtMs)
        assertTrue(box.due(t0 + 10 + QuickIntentOutbox.RETRY_WINDOW_MS).isEmpty())
    }

    @Test
    fun anIntentThatNeverReachedAPhoneWaitsADay() {
        val box = QuickIntentOutbox()
        box.add("later today", "tag-a", t0, nextId)
        assertEquals(1, box.due(t0 + 23 * 3_600_000L).size)
        assertTrue(box.due(t0 + 24 * 3_600_000L).isEmpty())
    }

    @Test
    fun noOwnerEmptyOrLongWordsOrAFullBoxMakeNoIntent() {
        val box = QuickIntentOutbox()
        assertNull(box.add("hi there", null, t0, nextId))
        assertNull(box.add("hi there", "", t0, nextId))
        assertNull(box.add("   ", "tag-a", t0, nextId))
        assertNull(box.add("a".repeat(QuickIntentOutbox.MAX_CHARS + 1), "tag-a", t0, nextId))
        repeat(QuickIntentOutbox.MAX_PENDING) { box.add("one", "tag-a", t0, nextId) }
        assertNull(box.add("one more", "tag-a", t0, nextId))
    }

    @Test
    fun twoTapsAreTwoIdsAndTheDefaultIdFitsThePhonesRule() {
        val box = QuickIntentOutbox()
        val a = box.add("same", "tag-a", t0)!!
        val b = box.add("same", "tag-a", t0)!!
        assertNotEquals(a.id, b.id)
        assertTrue(Regex("^[A-Za-z0-9._-]{8,64}$").matches(a.id))
    }

    @Test
    fun anotherOwnerOnThePhoneDropsTheOldOwnersWords() {
        val box = QuickIntentOutbox()
        box.add("old", "tag-a", t0, nextId)
        val keep = box.add("new", "tag-b", t0, nextId)!!
        box.ownerChanged("tag-b")
        assertEquals(listOf(keep.id), box.pending.map { it.id })
        box.ownerChanged(null)
        assertTrue(box.pending.isEmpty())
    }

    @Test
    fun keptAcrossARestart() {
        val box = QuickIntentOutbox()
        val made = box.add("saved", "tag-a", t0, nextId)!!
        box.markSent(made.id, t0 + 3)
        val back = QuickIntentOutbox(box.pending)
        assertEquals(box.pending, back.pending)
    }
}
