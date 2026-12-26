package com.mustafakaankocak.lifeos.wear

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognizerIntent
import android.view.Gravity
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.DataMapItem
import com.google.android.gms.wearable.MessageClient
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.Wearable
import org.json.JSONArray
import org.json.JSONObject

/**
 * L2-165 — the LifeOS Wear OS app: one tap on "Tell LifeOS" opens the
 * system's speech input; the words go to the phone as a quick intent
 * `{id, text, owner}` over Google's data layer (`WearIntentBridge` in the
 * phone app answers with `{id, result}`). The phone decides; the watch keeps
 * only the owner tag the phone sent and the words until the phone answered
 * ([QuickIntentOutbox], in this app's own preferences, out of backups).
 * Nothing of the phone is shown or kept here.
 */
class TellActivity : Activity(), MessageClient.OnMessageReceivedListener, DataClient.OnDataChangedListener {
    private lateinit var status: TextView
    private lateinit var tell: Button
    private val prefs by lazy { getSharedPreferences(PREFS, Context.MODE_PRIVATE) }
    private lateinit var outbox: QuickIntentOutbox
    private var owner: String? = null
    private val inFlight = mutableSetOf<String>()
    private val main = Handler(Looper.getMainLooper())
    private val retry = object : Runnable {
        override fun run() {
            flush()
            main.postDelayed(this, RETRY_EVERY_MS)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        outbox = QuickIntentOutbox(readOutbox())
        owner = prefs.getString(KEY_OWNER, null)
        status = TextView(this).apply { gravity = Gravity.CENTER }
        tell = Button(this).apply {
            text = getString(R.string.wear_tell)
            setOnClickListener { askWords() }
        }
        setContentView(
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.CENTER
                setPadding(24, 24, 24, 24)
                addView(tell)
                addView(status)
            },
        )
        render(null)
    }

    override fun onResume() {
        super.onResume()
        Wearable.getMessageClient(this).addListener(this)
        Wearable.getDataClient(this).addListener(this)
        Wearable.getDataClient(this).getDataItems().addOnSuccessListener { items ->
            items.forEach { item -> if (item.uri.path == OWNER_PATH) takeOwner(DataMapItem.fromDataItem(item).dataMap.getString(KEY_OWNER)) }
            items.release()
        }
        main.post(retry)
    }

    override fun onPause() {
        main.removeCallbacks(retry)
        Wearable.getMessageClient(this).removeListener(this)
        Wearable.getDataClient(this).removeListener(this)
        super.onPause()
    }

    private fun askWords() {
        val ask = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_PROMPT, getString(R.string.wear_prompt))
        try {
            // A plain Activity has no result launcher; that needs androidx.activity.
            @Suppress("DEPRECATION")
            startActivityForResult(ask, ASK_WORDS)
        } catch (_: ActivityNotFoundException) {
            render(PhoneAnswer.FINAL)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        // The answer of startActivityForResult above comes only through here.
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != ASK_WORDS || resultCode != RESULT_OK) return
        val words = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull() ?: return
        if (outbox.add(words, owner, System.currentTimeMillis()) == null) return
        save()
        render(null)
        flush()
    }

    private fun flush() {
        val due = outbox.due(System.currentTimeMillis())
        save()
        render(null)
        if (due.isEmpty()) return
        Wearable.getNodeClient(this).connectedNodes.addOnSuccessListener { nodes ->
            if (nodes.isEmpty()) return@addOnSuccessListener
            for (intent in due) {
                if (!inFlight.add(intent.id)) continue
                val bytes = JSONObject()
                    .put("id", intent.id)
                    .put("text", intent.text)
                    .put("owner", intent.owner)
                    .toString()
                    .toByteArray(Charsets.UTF_8)
                var left = nodes.size
                for (node in nodes) {
                    Wearable.getMessageClient(this).sendMessage(node.id, INTENT_PATH, bytes)
                        .addOnSuccessListener {
                            outbox.markSent(intent.id, System.currentTimeMillis())
                            save()
                        }
                        .addOnCompleteListener { if (--left == 0) inFlight.remove(intent.id) }
                }
            }
        }
    }

    override fun onMessageReceived(event: MessageEvent) {
        if (event.path != RESULT_PATH) return
        val reply = runCatching { JSONObject(String(event.data, Charsets.UTF_8)) }.getOrNull() ?: return
        val id = reply.optString("id")
        if (outbox.pending.none { it.id == id }) return
        val meaning = outbox.answer(id, reply.optString("result"))
        save()
        render(meaning)
    }

    override fun onDataChanged(events: DataEventBuffer) {
        events.forEach { event ->
            if (event.type == DataEvent.TYPE_CHANGED && event.dataItem.uri.path == OWNER_PATH) {
                takeOwner(DataMapItem.fromDataItem(event.dataItem).dataMap.getString(KEY_OWNER))
            }
        }
        events.release()
    }

    private fun takeOwner(tag: String?) {
        val next = tag?.takeIf { it.isNotEmpty() }
        if (next == owner) return
        owner = next
        prefs.edit().putString(KEY_OWNER, next).apply()
        outbox.ownerChanged(next)
        save()
        render(null)
        flush()
    }

    private fun render(last: PhoneAnswer?) {
        tell.isEnabled = owner != null
        val waiting = outbox.pending.size
        status.text = when {
            owner == null -> getString(R.string.wear_no_owner)
            waiting > 0 -> getString(R.string.wear_waiting, waiting)
            last == PhoneAnswer.DELIVERED -> getString(R.string.wear_sent)
            last == PhoneAnswer.FINAL -> getString(R.string.wear_not_taken)
            else -> ""
        }
    }

    private fun readOutbox(): List<PendingIntent> = runCatching {
        val list = JSONArray(prefs.getString(KEY_OUTBOX, "[]"))
        (0 until list.length()).map { i ->
            val o = list.getJSONObject(i)
            PendingIntent(
                id = o.getString("id"),
                text = o.getString("text"),
                owner = o.getString("owner"),
                madeAtMs = o.getLong("madeAt"),
                firstSentAtMs = if (o.has("firstSentAt")) o.getLong("firstSentAt") else null,
                sends = o.optInt("sends", 0),
            )
        }
    }.getOrDefault(emptyList())

    private fun save() {
        val list = JSONArray()
        for (p in outbox.pending) {
            list.put(
                JSONObject().put("id", p.id).put("text", p.text).put("owner", p.owner).put("madeAt", p.madeAtMs).put("sends", p.sends)
                    .apply { p.firstSentAtMs?.let { put("firstSentAt", it) } },
            )
        }
        prefs.edit().putString(KEY_OUTBOX, list.toString()).apply()
    }

    companion object {
        /** Paths shared with the phone's `WearIntentBridge`. */
        const val OWNER_PATH = "/lifeos/owner"
        const val INTENT_PATH = "/lifeos/intent"
        const val RESULT_PATH = "/lifeos/result"
        private const val PREFS = "lifeos_watch"
        private const val KEY_OWNER = "owner"
        private const val KEY_OUTBOX = "outbox"
        private const val ASK_WORDS = 1
        private const val RETRY_EVERY_MS = 30_000L
    }
}
