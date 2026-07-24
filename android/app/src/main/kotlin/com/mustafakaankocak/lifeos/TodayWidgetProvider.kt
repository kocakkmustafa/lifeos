package com.mustafakaankocak.lifeos

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * v2 L9.2 — LifeOS "Bugün" ana ekran widget'ı.
 *
 * Veri Flutter tarafından `home_widget` paketi üzerinden SharedPreferences'a
 * yazılır (bkz. `lib/core/services/home_widget_service.dart`): `summary`
 * (örn. "Bugün 3/5 rutin") ve `date` (örn. "24.07"). Bu sınıf yalnız o
 * veriyi okuyup RemoteViews'a basar — hesaplama/lokalize metin üretimi hep
 * Dart tarafında (`lib/domain/compute/widget_summary.dart`).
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
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.lifeos_today_widget).apply {
                val summary = widgetData.getString("summary", null)
                setTextViewText(
                    R.id.lifeos_widget_summary,
                    summary ?: "Bugün planlı rutin yok",
                )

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
