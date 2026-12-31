package com.mustafakaankocak.lifeos

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.telephony.TelephonyManager
import android.view.WindowManager
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.TimeZone

class MainActivity : FlutterFragmentActivity() {
    // LIFE-P1-04a: paylaşılan düz metin. Soğuk başlangıçta Dart `takeInitial`
    // ile tek sefer alır; çalışırken (onNewIntent) `onShared` ile itilir.
    private var pendingSharedText: String? = null
    private var shareChannel: MethodChannel? = null
    private val recentsPreview = RecentsPreviewGuard(this)

    private fun sharedTextFrom(intent: Intent?): String? {
        if (intent?.action != Intent.ACTION_SEND || intent.type != "text/plain") return null
        val text = intent.getStringExtra(Intent.EXTRA_TEXT)
        // Aynı intent yeniden işlenmesin (ekran döndürme/yeniden oluşturma).
        intent.action = null
        return text?.takeIf { it.isNotBlank() }
    }

    // L2-163: a Tell launch (quick settings tile, Tell widget, app icon
    // shortcut) carries lifeos://capture?voice=1. Flutter's own link handling
    // would give that address to the router as a page right after the chat
    // opened, and the person stayed where they were. So the link is taken out
    // of the intent before Flutter sees it and handed to Dart on
    // `lifeos.quick_capture`, like the iPhone's bridge does (AppDelegate).
    private var pendingQuickLink: String? = null
    private var quickChannel: MethodChannel? = null

    private fun takeQuickLink(intent: Intent?): String? {
        if (intent?.action != HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION) return null
        val data = intent.data ?: return null
        if (data.scheme != "lifeos" || data.host != "capture") return null
        intent.data = null
        return data.toString()
    }

    /** A running app: pushed to Dart; kept for `takeLaunchUrl` if Dart cannot take it now. */
    private fun deliverQuickLink(link: String) {
        val channel = quickChannel
        if (channel == null) {
            pendingQuickLink = link
            return
        }
        channel.invokeMethod("open", link, object : MethodChannel.Result {
            override fun success(result: Any?) {}
            override fun error(code: String, message: String?, details: Any?) {
                pendingQuickLink = link
            }
            override fun notImplemented() {
                pendingQuickLink = link
            }
        })
    }

    override fun onNewIntent(intent: Intent) {
        val quickLink = takeQuickLink(intent) // before Flutter reads the intent
        super.onNewIntent(intent)
        if (quickLink != null) {
            deliverQuickLink(quickLink)
            return
        }
        val text = sharedTextFrom(intent) ?: return
        val channel = shareChannel
        if (channel != null) {
            channel.invokeMethod("onShared", text)
        } else {
            pendingSharedText = text
        }
    }

    // L2-118: e-posta bağlantısı tek kullanımlıktır. Sistem etkinliği yeniden
    // kurarken ya da son uygulamalardan açarken eski intent'i yeniden verir;
    // bağlantı ikinci kez açılıp yanıltıcı "süresi dolmuş" iletisi göstermesin.
    // İkisi de aynı bağlantıdır: https adresi ve sayfa düğmesinin şeması.
    private fun dropReplayedLink(savedInstanceState: Bundle?) {
        val fromHistory = intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        val isMailLink = intent.data?.scheme in setOf("https", "io.supabase.lifeos")
        if ((savedInstanceState != null || fromHistory) && isMailLink) {
            intent.data = null
        }
        // L2-163: a Tell tap (widget, tile, shortcut) is one request. Opened
        // again from recent apps, the old launch intent must not start the
        // microphone a second time.
        val isQuickLink = intent.action == HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
        if ((savedInstanceState != null || fromHistory) && isQuickLink) {
            intent.action = Intent.ACTION_MAIN
            intent.data = null
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        dropReplayedLink(savedInstanceState) // Flutter adresi super içinde okur.
        pendingQuickLink = takeQuickLink(intent) // L2-163: not a router page
        // L2-104: two engines must not plan notices at once.
        ZoneChangedReceiver.endOwn?.invoke()
        super.onCreate(savedInstanceState)
        pendingSharedText = sharedTextFrom(intent)
        // YENİ-57 (karar): ekran görüntüsü engellenmez; güvenli pencere bayrağı
        // yalnız kod gösteren ekranlar açıkken konur (L2-125, lifeos.secure_window).
        // L2-027: son uygulamalar önizlemesi kilit kapalıyken de içerik göstermez.
        recentsPreview.onCreate()
    }

    override fun onUserLeaveHint() {
        recentsPreview.onLeaving()
        super.onUserLeaveHint()
    }

    // L2-027: Activity.startActivity and the activity result launchers for
    // intents end here (not intent senders). A screen LifeOS opens itself is
    // no leaving of the person.
    @Deprecated("Deprecated in Java")
    override fun startActivityForResult(intent: Intent, requestCode: Int, options: Bundle?) {
        recentsPreview.onOwnStart()
        try {
            super.startActivityForResult(intent, requestCode, options)
        } catch (e: Throwable) {
            recentsPreview.onOwnStartFailed() // nothing opened: no hint follows
            throw e
        }
    }

    override fun onResume() {
        super.onResume()
        recentsPreview.onBack()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // L2-104: the zone of the phone changes while the app lives.
        zoneChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ZoneChangedReceiver.CHANNEL)
        ZoneChangedReceiver.openApp = zoneChannel
        // L2-165: quick intents from a Wear OS watch (start only after Dart's `owner`).
        wearBridge = WearIntentBridge(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // L2-163: the Tell link that started the app or waited for Dart; once.
        quickChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.quick_capture").also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "takeLaunchUrl") {
                    val link = pendingQuickLink
                    pendingQuickLink = null
                    result.success(link)
                } else {
                    result.notImplemented()
                }
            }
        }
        shareChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.share").also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method == "takeInitial") {
                    val text = pendingSharedText
                    pendingSharedText = null
                    result.success(text)
                } else {
                    result.notImplemented()
                }
            }
        }
        // L2-125: secure window only while a screen shows a recovery or
        // pairing code (no picture in the recent apps, no screenshot); taken
        // away when that screen closes. The rest of the app keeps screenshots.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.secure_window")
            .setMethodCallHandler { call, result ->
                if (call.method != "set") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (call.argument<Boolean>("on") == true) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                result.success(null)
            }
        // L2-198: the crash reports of the Android side, on only while crash
        // reporting is on; they start with their text filter.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CrashReports.CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method != "set") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (call.argument<Boolean>("on") == true) {
                    val runs = CrashReports.start(
                        applicationContext,
                        call.argument<String>("dsn"),
                        call.argument<String>("environment"),
                    )
                    result.success(runs && CrashReports.turnOn())
                } else {
                    CrashReports.turnOff()
                    result.success(false)
                }
            }
        // L2-103: where the phone is, for the help lines of the crisis card:
        // the country of the mobile network (needs no permission) and the
        // time zone id. Read on each call; nothing is kept, logged or sent.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.device.country")
            .setMethodCallHandler { call, result ->
                if (call.method != "where") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val network = try {
                    (getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager)
                        ?.networkCountryIso?.takeIf { it.isNotBlank() }
                } catch (e: Exception) {
                    null
                }
                val zone = try {
                    TimeZone.getDefault().id
                } catch (e: Exception) {
                    null
                }
                result.success(mapOf("network" to network, "zone" to zone))
            }
        // L2-065: the text of a picked photo, read in a process without network.
        imageTextBridge = ImageTextBridge(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        // FK6: fiş metni cihazda okunur (paketli ML Kit). Köprü dosyayı
        // yalnız okur; silme Dart tarafında, tarama bitince yapılır.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lifeos.receipt.ocr")
            .setMethodCallHandler { call, result ->
                if (call.method != "readLines") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("invalid_arguments", null, null)
                    return@setMethodCallHandler
                }
                val image = try {
                    InputImage.fromFilePath(this, Uri.fromFile(File(path)))
                } catch (e: Exception) {
                    result.error("ocr_failed", null, null)
                    return@setMethodCallHandler
                }
                // 32 bit cihazlarda OCR kütüphanesi pakette yok (16 KiB kapısı,
                // build.gradle.kts): yükleme hatası Error'dur, Exception değil.
                try {
                    val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
                    recognizer.process(image)
                        .addOnSuccessListener { text ->
                            result.success(textRows(text.textBlocks.flatMap { it.lines }))
                        }
                        .addOnFailureListener { result.error("ocr_failed", null, null) }
                        .addOnCompleteListener { recognizer.close() }
                } catch (e: Throwable) {
                    result.error("ocr_unavailable", null, null)
                }
            }
    }

    private var zoneChannel: MethodChannel? = null
    private var wearBridge: WearIntentBridge? = null
    private var imageTextBridge: ImageTextBridge? = null

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        // Another activity of the app may be the open one by now.
        if (ZoneChangedReceiver.openApp === zoneChannel) ZoneChangedReceiver.openApp = null
        zoneChannel = null
        quickChannel?.setMethodCallHandler(null)
        quickChannel = null
        wearBridge?.detach()
        wearBridge = null
        imageTextBridge?.detach()
        imageTextBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
