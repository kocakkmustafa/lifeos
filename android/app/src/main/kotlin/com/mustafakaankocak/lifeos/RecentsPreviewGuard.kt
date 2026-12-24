package com.mustafakaankocak.lifeos

import android.app.Activity
import android.os.Build
import android.util.TypedValue
import android.view.View
import android.view.ViewGroup

/**
 * L2-027: the recent-apps preview never shows the content, with the app lock
 * on or off. The person's own screenshots stay allowed (no secure flag).
 *
 * - Android 13 and newer: the system draws no preview of this activity
 *   (`setRecentsScreenshotEnabled(false)`); the card shows the app's icon.
 * - Below Android 13, best effort only: a plain native view in the window
 *   background colour is laid over the Flutter view at `onUserLeaveHint`, and
 *   taken away at `onResume`. A native view draws without Flutter, whose
 *   frames stop in the background. Not at `onPause` or focus loss, so that a
 *   pulled-down notification shade or an incoming call do not blank the app.
 *   Not when LifeOS itself opened the next screen (a picker, the share
 *   sheet, a purchase sheet: [onOwnStart]), so the app behind it stays as it
 *   is. Not in multi-window mode: there the window stays visible beside the
 *   other app.
 *
 * What stays below Android 13, written as it is (the product keeps the
 * person's screenshots, so no secure flag closes these):
 * - The cover is likely in time only for the Home button. The recent-apps
 *   button and the swipe-up gesture run the launcher's recents animation,
 *   which takes the preview before this hint comes: there the card usually
 *   shows the last frame. Not checked on a device.
 * - Leaving without the hint (a call, a notification that opens another app),
 *   leaving from a screen LifeOS opened itself (also a link opened in the
 *   browser) and multi-window mode are not covered.
 * - A system permission dialog and a screen opened through an intent sender
 *   (sign-in or update sheets) are not seen by [onOwnStart]: the app behind
 *   them shows the plain colour until the person is back.
 * - An own start with `FLAG_ACTIVITY_NO_USER_ACTION` brings no hint, so the
 *   next Home press of the person is not covered once.
 * - The colour follows the system theme, which may differ from the app's.
 */
class RecentsPreviewGuard(private val activity: Activity) {
    private var cover: View? = null
    private var ownStart = false

    /** Called from `onCreate`. */
    fun onCreate() {
        // Same bound as [usesSystemSwitch]; written out for the API check.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.setRecentsScreenshotEnabled(false)
        }
    }

    /** Called when LifeOS itself starts another activity (`startActivityForResult`). */
    fun onOwnStart() {
        ownStart = true
    }

    /** The own start threw: nothing opened, so no hint follows. */
    fun onOwnStartFailed() {
        ownStart = false
    }

    /** Called from `onUserLeaveHint`. */
    fun onLeaving() {
        if (ownStart) {
            ownStart = false
            return
        }
        if (!coversOnLeave(Build.VERSION.SDK_INT, activity.isInMultiWindowMode)) return
        if (cover != null) return
        val view = View(activity).apply {
            setBackgroundColor(windowBackgroundColor())
            importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS
        }
        activity.addContentView(
            view,
            ViewGroup.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT),
        )
        cover = view
    }

    /** Called from `onResume`. */
    fun onBack() {
        ownStart = false
        val view = cover ?: return
        (view.parent as? ViewGroup)?.removeView(view)
        cover = null
    }

    private fun windowBackgroundColor(): Int {
        val value = TypedValue()
        val found = activity.theme.resolveAttribute(android.R.attr.colorBackground, value, true)
        return if (found && value.type >= TypedValue.TYPE_FIRST_COLOR_INT &&
            value.type <= TypedValue.TYPE_LAST_COLOR_INT
        ) {
            value.data
        } else {
            0xFF000000.toInt()
        }
    }

    companion object {
        /** Android 13 (API 33) added the system switch for the preview. */
        const val SYSTEM_SWITCH_API = 33

        fun usesSystemSwitch(sdkInt: Int): Boolean = sdkInt >= SYSTEM_SWITCH_API

        fun coversOnLeave(sdkInt: Int, inMultiWindow: Boolean): Boolean =
            !usesSystemSwitch(sdkInt) && !inMultiWindow
    }
}
