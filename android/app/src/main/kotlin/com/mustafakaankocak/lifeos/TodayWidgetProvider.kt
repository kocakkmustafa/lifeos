package com.mustafakaankocak.lifeos

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Locale

/**
 * v2 L9.2 — LifeOS "Bugün" ana ekran widget'ı.
 *
 * Veri Flutter tarafından `home_widget` paketi üzerinden SharedPreferences'a
 * yazılır (bkz. `lib/core/services/home_widget_service.dart`): `summary`
 * (örn. "Bugün 3/5 rutin") ve `date` (örn. "24.07"). Bu sınıf yalnız o
 * veriyi okuyup RemoteViews'a basar. Normal özet Dart'ta üretilir; yalnız
 * paylaşılan özet yokken aşağıdaki yedek metin OS dilini kullanır.
 *
 * `summary` verisi henüz hiç yazılmadıysa (widget uygulama hiç açılmadan
 * ana ekrana eklendiyse) yedek metin cihazın sistem diline göre seçilir —
 * TR-dışı bir cihazda sabit Türkçe metin göstermemek için.
 *
 * Tıklama uygulamayı açar (MainActivity).
 *
 * L2-163: yalnız ana ekran kategorisinde (`lifeos_today_widget_info.xml`):
 * kilit ekranına konamaz, telefon kilitliyken özet görünmez.
 */
class TodayWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        // OS-process fallback only; an existing shared summary is unchanged.
        // Flutter overrides are not read here; snapshot refresh remains the responsibility of the app owner.
        val fallbackSummary = nativeFallbackSummary(context)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.lifeos_today_widget).apply {
                // L2-162/L2-163: a summary is shown only with the owner tag the
                // app writes beside it; an untagged one is never shown, and the
                // app clears another owner's at start.
                val tagged = widgetData.getString("owner", null) != null
                val summary = if (tagged) widgetData.getString("summary", null) else null
                setTextViewText(R.id.lifeos_widget_summary, summary ?: fallbackSummary)

                val date = if (tagged) widgetData.getString("date", null) else null
                setTextViewText(R.id.lifeos_widget_date, date ?: "")

                val pendingIntent =
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.lifeos_widget_container, pendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun supportedNativeWidgetTag(identifier: String): String? {
        val tokens = identifier.replace('_', '-').lowercase(Locale.ROOT).split('-')
        val language = tokens.firstOrNull() ?: return null
        val subtags = tokens.drop(1).takeWhile { it.length > 1 }
        if (language == "zh") {
            val script = subtags.firstOrNull { it.length == 4 && it.all { c -> c.isLetter() } }
            val region = subtags.firstOrNull {
                (it.length == 2 && it.all { c -> c.isLetter() }) ||
                    (it.length == 3 && it.all { c -> c.isDigit() })
            }
            if (script == "hant" || (script == null && region in setOf("tw", "hk", "mo"))) {
                return null
            }
            if (script != null && script != "hans") return null
            return "zh-Hans"
        }
        return when (language) {
            "tr" -> "tr"
            "en" -> "en"
            "es" -> "es-419"
            "pt" -> "pt-BR"
            "de" -> "de"
            "fr" -> "fr"
            "ja" -> "ja"
            "ar" -> "ar"
            "it" -> "it"
            "ko" -> "ko"
            "id" -> "id"
            "pl" -> "pl"
            "hi" -> "hi"
            else -> null
        }
    }

    // OS preference order only. Existing SharedPreferences text remains unchanged;
    // an app UI override must refresh its own snapshot through the Dart owner.
    private fun nativeFallbackSummary(context: Context): String {
        val preferences = context.resources.configuration.locales
        var selectedTag = "en"
        for (index in 0 until preferences.size()) {
            val tag = supportedNativeWidgetTag(preferences[index].toLanguageTag())
            if (tag != null) {
                selectedTag = tag
                break
            }
        }
        return when (selectedTag) {
            "tr" -> "Bugün planlı rutin yok"
            "en" -> "No routines planned today"
            "es-419" -> "No hay rutinas planeadas para hoy"
            "pt-BR" -> "Nenhuma rotina planejada hoje"
            "de" -> "Heute keine Routinen geplant"
            "fr" -> "Aucune routine prévue aujourd’hui"
            "ja" -> "今日のルーティンの予定はありません"
            "ar" -> "لا توجد روتينات مخططة اليوم"
            "it" -> "Nessuna routine prevista oggi"
            "ko" -> "오늘 계획된 루틴이 없습니다"
            "id" -> "Tidak ada rutinitas direncanakan hari ini"
            "pl" -> "Na dziś nie zaplanowano rutyn"
            "hi" -> "आज कोई दिनचर्या तय नहीं है"
            "zh-Hans" -> "今天没有计划中的例行事项"
            else -> "No routines planned today"
        }
    }
}
