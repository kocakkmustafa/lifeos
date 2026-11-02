package com.mustafakaankocak.lifeos

import android.annotation.SuppressLint
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.service.quicksettings.TileService
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * FK7 — hızlı ayarlar "Anlat" kutucuğu. Dokunuş, "Anlat" widget'ıyla aynı
 * açık intent'le (`lifeos://capture?voice=1`) uygulamayı açar; Dart Bugün'ü
 * açıp mikrofonu uygulama kilidi açıkken başlatır. Hiçbir şey kaydetmez.
 */
class TellTileService : TileService() {

    @SuppressLint("StartActivityAndCollapseDeprecated")
    override fun onClick() {
        super.onClick()
        val uri = Uri.parse("lifeos://capture?voice=1")
        if (Build.VERSION.SDK_INT >= 34) {
            startActivityAndCollapse(
                HomeWidgetLaunchIntent.getActivity(this, MainActivity::class.java, uri),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(
                Intent(this, MainActivity::class.java).apply {
                    action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
                    data = uri
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                },
            )
        }
    }
}
