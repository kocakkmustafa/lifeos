package com.mustafakaankocak.lifeos

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** L2-153: which settings screen is asked for on which Android version. */
class HealthConnectSettingsTest {
    private val asked = mutableListOf<HealthConnectSettings.Target>()

    @Test
    fun `Android 8 to 13 asks for the settings of the Health Connect app`() {
        for (sdk in 26..33) {
            asked.clear()
            assertTrue("sdk $sdk", HealthConnectSettings.open(sdk) { asked += it })
            assertEquals(
                "sdk $sdk",
                listOf(
                    HealthConnectSettings.Target(
                        action = "androidx.health.ACTION_HEALTH_CONNECT_SETTINGS",
                        packageName = "com.google.android.apps.healthdata",
                    ),
                ),
                asked,
            )
        }
    }

    @Test
    fun `Android 14 and newer starts nothing here`() {
        for (sdk in 34..37) {
            assertFalse("sdk $sdk", HealthConnectSettings.open(sdk) { asked += it })
        }
        assertTrue(asked.isEmpty())
    }

    @Test
    fun `a phone without the Health Connect app says it opened nothing`() {
        assertFalse(HealthConnectSettings.open(33) { throw IllegalStateException("no such screen") })
    }
}
