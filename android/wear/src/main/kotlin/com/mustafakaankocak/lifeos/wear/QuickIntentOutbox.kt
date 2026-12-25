package com.mustafakaankocak.lifeos.wear

import java.util.UUID

/**
 * L2-165 — the watch's outbox of quick intents (plain Kotlin, tested without
 * a watch). The same rules as the watchOS app (`QuickIntentOutbox.swift`):
 *
 * A tap makes ONE intent with an id made here; every retry carries the same
 * id, and the phone's gate answers a retry of an accepted id as `duplicate`,
 * so one tap is one draft on the phone. The phone decides; the watch only
 * asks and keeps the words until the phone answered:
 * - `accepted` or `duplicate`: delivered, the words go.
 * - `refused`, `invalid`, `notAllowed`, `locked`: final, the words go.
 * - anything else (`later`, no answer, no connection): kept, sent again.
 *
 * The phone keeps an accepted id for ten minutes, so an intent stops being
 * retried nine minutes after a send whose outcome is unknown (it reached the
 * phone, no answer came). A `later` answer starts that clock again only when
 * it answers the ONLY send so far: after two sends an earlier one may have
 * been accepted (its answer lost, the phone restarted since). One that never reached a phone waits up to a day.
 * Nothing of the phone is kept here: no record, no health data, no key; only the owner tag the phone
 * sent and the person's own words until they are answered.
 */
data class PendingIntent(
    val id: String,
    val text: String,
    val owner: String,
    val madeAtMs: Long,
    val firstSentAtMs: Long? = null,
    val sends: Int = 0,
)

enum class PhoneAnswer {
    DELIVERED,
    FINAL,
    LATER;

    companion object {
        fun of(result: String?): PhoneAnswer = when (result) {
            "accepted", "duplicate" -> DELIVERED
            "refused", "invalid", "notAllowed", "locked" -> FINAL
            else -> LATER
        }
    }
}

class QuickIntentOutbox(pending: List<PendingIntent> = emptyList()) {
    private val items = pending.toMutableList()

    val pending: List<PendingIntent> get() = items.toList()

    /** A tap with [text]. Null when there is no owner yet, the words are
     * empty or too long, or too many wait already. */
    fun add(
        text: String,
        owner: String?,
        nowMs: Long,
        makeId: () -> String = { UUID.randomUUID().toString() },
    ): PendingIntent? {
        val words = text.trim()
        if (owner.isNullOrEmpty() || words.isEmpty() || words.length > MAX_CHARS ||
            items.size >= MAX_PENDING
        ) {
            return null
        }
        val intent = PendingIntent(makeId(), words, owner, nowMs)
        items.add(intent)
        return intent
    }

    /** What to send now; drops what may no longer be retried. */
    fun due(nowMs: Long): List<PendingIntent> {
        items.removeAll { intent ->
            val sent = intent.firstSentAtMs
            if (sent != null) nowMs - sent >= RETRY_WINDOW_MS else nowMs - intent.madeAtMs >= WAIT_LIMIT_MS
        }
        return pending
    }

    /** [id] left the watch for a connected phone. */
    fun markSent(id: String, nowMs: Long) {
        val i = items.indexOfFirst { it.id == id }
        if (i < 0) return
        items[i] = items[i].copy(firstSentAtMs = items[i].firstSentAtMs ?: nowMs, sends = items[i].sends + 1)
    }

    /** The phone's answer for [id]; returns what it meant. */
    fun answer(id: String, result: String?): PhoneAnswer {
        val meaning = PhoneAnswer.of(result)
        if (meaning == PhoneAnswer.LATER) {
            val i = items.indexOfFirst { it.id == id }
            if (i >= 0 && items[i].sends <= 1) items[i] = items[i].copy(firstSentAtMs = null, sends = 0)
        } else {
            items.removeAll { it.id == id }
        }
        return meaning
    }

    /** The phone's owner changed: intents made for another owner would be
     * refused there, so their words go now. */
    fun ownerChanged(owner: String?) {
        items.removeAll { it.owner != owner }
    }

    companion object {
        const val RETRY_WINDOW_MS = 9 * 60 * 1000L
        const val WAIT_LIMIT_MS = 24 * 60 * 60 * 1000L
        const val MAX_PENDING = 20
        const val MAX_CHARS = 500
    }
}
