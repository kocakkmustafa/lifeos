package com.mustafakaankocak.lifeos

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.google.android.gms.wearable.MessageClient
import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.PutDataMapRequest
import com.google.android.gms.wearable.Wearable
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * L2-165 — the phone side of the Wear OS app, the twin of `WatchIntentBridge`
 * in `AppDelegate.swift`, on the same channel `lifeos.watch`.
 *
 * Nothing starts before Dart sent the owner tag (`owner`), which Dart does
 * only while its release switch is on. Then the tag goes to the watch as a
 * data item, and a watch message `{id, text, owner}` on [INTENT_PATH] is
 * handed to Dart (`intent`); its answer (one per id, also for retries) goes
 * back to that watch as `{id, result}` on [RESULT_PATH]. Without a Dart
 * answer the watch hears `later` and retries with the same id. Only while
 * the app runs; a closed app answers `later` through [WearLaterService].
 * Nothing is saved or decided here.
 */
class WearIntentBridge(private val context: Context, messenger: BinaryMessenger) :
    MessageClient.OnMessageReceivedListener {
    private val channel = MethodChannel(messenger, "lifeos.watch")
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler { call, result ->
            val tag = call.arguments as? String
            if (call.method != "owner" || tag == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            pushOwner(tag)
            result.success(null)
        }
    }

    private fun pushOwner(tag: String) {
        val request = PutDataMapRequest.create(OWNER_PATH).apply {
            dataMap.putString("owner", tag)
        }.asPutDataRequest().setUrgent()
        Wearable.getDataClient(context).putDataItem(request)
        if (!listening) {
            Wearable.getMessageClient(context).addListener(this)
            listening = true
        }
    }

    override fun onMessageReceived(event: MessageEvent) {
        if (event.path != INTENT_PATH) return
        val message = runCatching { JSONObject(String(event.data, Charsets.UTF_8)) }.getOrNull() ?: return
        val id = message.optString("id")
        val args = mapOf(
            "id" to id,
            "text" to message.optString("text"),
            "owner" to message.optString("owner"),
        )
        main.post {
            channel.invokeMethod(
                "intent",
                args,
                object : MethodChannel.Result {
                    override fun success(answer: Any?) = reply(event.sourceNodeId, id, answer as? String)
                    override fun error(code: String, msg: String?, details: Any?) = reply(event.sourceNodeId, id, null)
                    override fun notImplemented() = reply(event.sourceNodeId, id, null)
                },
            )
        }
    }

    private fun reply(node: String, id: String, answer: String?) {
        val bytes = JSONObject().put("id", id).put("result", answer ?: "later").toString().toByteArray(Charsets.UTF_8)
        Wearable.getMessageClient(context).sendMessage(node, RESULT_PATH, bytes)
    }

    /** The activity goes: no listener stays behind. */
    fun detach() {
        if (listening) Wearable.getMessageClient(context).removeListener(this)
        listening = false
        channel.setMethodCallHandler(null)
    }

    companion object {
        /** True while a bound engine listens; [WearLaterService] stays quiet then. */
        @Volatile
        var listening = false
            private set

        /** Paths shared with the watch's `TellActivity`. */
        const val OWNER_PATH = "/lifeos/owner"
        const val INTENT_PATH = "/lifeos/intent"
        const val RESULT_PATH = "/lifeos/result"
    }
}
