package com.mustafakaankocak.lifeos

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

/**
 * L2-104 - the phone changed its time zone. Android tells this also to an app
 * that is closed and asks no permission for it. The planned notices move to
 * the new clock: in the open app, else in an engine of its own that opens no
 * database (Dart: `lib/app/notices_zone_changed.dart`).
 */
class ZoneChangedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_TIMEZONE_CHANGED) return
        openApp?.let {
            it.invokeMethod("changed", null)
            return
        }
        // Two changes in a row: the newer zone counts.
        endOwn?.invoke()
        val app = context.applicationContext
        val pending = goAsync()
        val main = Handler(Looper.getMainLooper())
        var engine: FlutterEngine? = null
        var over = false
        fun end() {
            if (over) return
            over = true
            endOwn = null
            engine?.destroy()
            pending.finish()
        }
        endOwn = { end() }
        try {
            val loader = FlutterInjector.instance().flutterLoader()
            loader.startInitialization(app)
            loader.ensureInitializationComplete(app, null)
            val own = FlutterEngine(app)
            engine = own
            val messenger = own.dartExecutor.binaryMessenger
            MethodChannel(messenger, "lifeos.device.country")
                .setMethodCallHandler { call, result ->
                    if (call.method == "where") {
                        result.success(mapOf("zone" to TimeZone.getDefault().id))
                    } else {
                        result.notImplemented()
                    }
                }
            MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
                if (call.method == "done") {
                    result.success(null)
                    main.post { end() }
                } else {
                    result.notImplemented()
                }
            }
            own.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "package:lifeos/app/notices_zone_changed.dart",
                    "noticesAfterZoneChange",
                ),
            )
            // Android gives a receiver about ten seconds.
            main.postDelayed({ end() }, 8000)
        } catch (e: Exception) {
            // The next start of the app plans again.
            end()
        }
    }

    companion object {
        const val CHANNEL = "lifeos.notice.zone"

        /** Set while the app has an engine; used on the main thread only. */
        var openApp: MethodChannel? = null

        /** Ends the engine of its own; the app that opens plans by itself. */
        var endOwn: (() -> Unit)? = null
    }
}
