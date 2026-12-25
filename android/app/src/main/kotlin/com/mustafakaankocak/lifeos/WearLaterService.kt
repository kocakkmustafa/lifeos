package com.mustafakaankocak.lifeos

import com.google.android.gms.wearable.MessageEvent
import com.google.android.gms.wearable.Wearable
import com.google.android.gms.wearable.WearableListenerService
import org.json.JSONObject

/**
 * L2-165 — a watch intent while LifeOS on the phone is not running (or its
 * Dart side is not bound): the answer is `later`, so the watch keeps the
 * words and its retry clock starts again. Nothing is read, kept or decided
 * here; while [WearIntentBridge] listens, it answers instead.
 */
class WearLaterService : WearableListenerService() {
    override fun onMessageReceived(event: MessageEvent) {
        if (event.path != WearIntentBridge.INTENT_PATH || WearIntentBridge.listening) return
        val id = runCatching { JSONObject(String(event.data, Charsets.UTF_8)).optString("id") }.getOrNull() ?: return
        val bytes = JSONObject().put("id", id).put("result", "later").toString().toByteArray(Charsets.UTF_8)
        Wearable.getMessageClient(this).sendMessage(event.sourceNodeId, WearIntentBridge.RESULT_PATH, bytes)
    }
}
