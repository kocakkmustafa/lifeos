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
 */
class TodayWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        // OS-process fallback only; an existing shared summary is unchanged.
        // Flutter locale overrides refresh the snapshot through the app.
        val fallbackSummary = when (Locale.getDefault().language) {
            "tr" -> "Bugün planlı rutin yok"
            "en" -> "No routines planned today"
            "es" -> "No hay rutinas planeadas para hoy"
            "pt" -> "Nenhuma rotina planejada hoje"
            "de" -> "Heute keine Routinen geplant"
            "fr" -> "Aucune routine prévue aujourd’hui"
            "ja" -> "今日のルーティンの予定はありません"
            "ar" -> "لا توجد روتينات مخططة اليوم"
            else -> "No routines planned today"
        }

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.lifeos_today_widget).apply {
                val summary = widgetData.getString("summary", null)
                setTextViewText(R.id.lifeos_widget_summary, summary ?: fallbackSummary)

                val date = widgetData.getString("date", null)
                setTextViewText(R.id.lifeos_widget_date, date ?: "")

                val pendingIntent =
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.lifeos_widget_container, pendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
