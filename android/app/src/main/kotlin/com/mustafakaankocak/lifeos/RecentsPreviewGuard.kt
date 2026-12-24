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
 * - Below Android 13: a plain native view in the window background colour is
 *   laid over the Flutter view when the person leaves by Home or the recent
 *   apps (`onUserLeaveHint`), and taken away at `onResume`. A native view
 *   draws without Flutter, whose frames stop in the background. Not at
 *   `onPause`: a permission dialog, a share sheet or a file picker pause the
 *   activity too, and the app behind them must not go blank. Not in
 *   multi-window mode: there the window stays visible beside the other app.
 *
 * What stays below Android 13: the system takes the preview at a moment of its
 * own; where it is taken before the cover is drawn (swipe-up gesture on some
 * builds), the preview can still show the last frame. Leaving without that
 * hint (a call, a notification that opens another app) and multi-window mode
 * are not covered.
 */
class RecentsPreviewGuard(private val activity: Activity) {
    private var cover: View? = null

    /** Called from `onCreate`. */
    fun onCreate() {
        // Same bound as [usesSystemSwitch]; written out for the API check.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.setRecentsScreenshotEnabled(false)
        }
    }

    /** Called from `onUserLeaveHint`. */
    fun onLeaving() {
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
