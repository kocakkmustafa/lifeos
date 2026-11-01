package com.mustafakaankocak.lifeos

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * FK7 — "Anlat" widget'ı. Dokunuş uygulamayı `lifeos://capture?voice=1`
 * ile açar; Dart (`HomeWidget.widgetClicked`) Bugün'ü açıp mikrofonu
 * uygulama kilidi açıkken başlatır. Hiçbir şey onaysız kaydedilmez.
 * Bağlantı açık (explicit) bir PendingIntent'tir; uygulama dışarıya
 * `lifeos://` şeması yayınlamaz.
 */
class TellWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val pendingIntent = HomeWidgetLaunchIntent.getActivity(
            context,
            MainActivity::class.java,
            Uri.parse("lifeos://capture?voice=1"),
        )
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.lifeos_tell_widget).apply {
                setOnClickPendingIntent(R.id.lifeos_tell_container, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
