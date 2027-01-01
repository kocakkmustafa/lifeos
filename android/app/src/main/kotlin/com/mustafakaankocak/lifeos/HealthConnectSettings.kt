package com.mustafakaankocak.lifeos

import android.app.Activity
import android.content.Intent
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * L2-153: the settings of Health Connect. On Android 13 and older it is an app
 * of its own, and its permissions are not on the settings page of LifeOS. From
 * Android 14 it is part of the system: `open` answers false there and Dart
 * opens the settings page of the app, as before.
 */
object HealthConnectSettings {
    const val CHANNEL = "lifeos.health_connect_settings"

    /** Where a settings request goes: the intent's action and its package. */
    data class Target(val action: String, val packageName: String)

    /** The target on this Android version, null when Health Connect is no app of its own. */
    fun targetFor(sdk: Int): Target? =
        if (sdk >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            null
        } else {
            Target("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS", "com.google.android.apps.healthdata")
        }

    /** True only when the settings of Health Connect were opened. */
    fun open(sdk: Int, start: (Target) -> Unit): Boolean {
        val target = targetFor(sdk) ?: return false
        return try {
            start(target)
            true
        } catch (e: Exception) {
            false // not installed, or it takes no such request
        }
    }

    fun attach(activity: Activity, messenger: BinaryMessenger) =
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "open") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            result.success(
                open(Build.VERSION.SDK_INT) { target ->
                    activity.startActivity(Intent(target.action).setPackage(target.packageName))
                },
            )
        }
}
