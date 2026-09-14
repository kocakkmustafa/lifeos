package com.mustafakaankocak.lifeos

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine

// Public policy only. Never reuse the personal-data application's engine.
class HealthPermissionsRationaleActivity : FlutterFragmentActivity() {
    override fun getDartEntrypointFunctionName(): String = "healthPermissionsRationale"
    override fun getDartEntrypointLibraryUri(): String? = null
    override fun getDartEntrypointArgs(): List<String>? = null
    override fun getInitialRoute(): String = "/"
    override fun getCachedEngineId(): String? = null
    override fun getCachedEngineGroupId(): String? = null
    override fun shouldHandleDeeplinking(): Boolean = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Deliberately omit automatic plugins: this screen needs only Flutter's
        // built-in rendering, localization and SystemNavigator platform channel.
        // In particular, opening policy must not attach health/billing/auth SDKs.
    }
}
