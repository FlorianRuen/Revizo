package io.github.florianruen.revizo

import android.os.Build
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsAnimation
import androidx.annotation.RequiresApi

/**
 * Asks Android for the current insets each time the keyboard has finished
 * opening or closing.
 *
 * Flutter 3.50 can send the app the keyboard's old height at the end of that
 * animation: with the keyboard closed, every page then stops where its top
 * edge was (issue #132, https://github.com/flutter/flutter/issues/191156).
 * The current insets, sent just after, replace the old ones.
 *
 * To remove once Flutter stable contains the fix: issue #133.
 */
@RequiresApi(Build.VERSION_CODES.R)
class KeyboardInsetsWorkaround private constructor(
    private val decorView: View,
) : WindowInsetsAnimation.Callback(DISPATCH_MODE_CONTINUE_ON_SUBTREE) {
    override fun onProgress(
        insets: WindowInsets,
        runningAnimations: List<WindowInsetsAnimation>,
    ): WindowInsets = insets

    override fun onEnd(animation: WindowInsetsAnimation) {
        if (animation.typeMask and WindowInsets.Type.ime() != 0) {
            // Posted: this runs before Flutter's own onEnd, which sends the
            // old height.
            decorView.post { decorView.requestApplyInsets() }
        }
    }

    companion object {
        /** On Android 11 and later: Flutter follows no animation before. */
        fun install(decorView: View) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                decorView.setWindowInsetsAnimationCallback(KeyboardInsetsWorkaround(decorView))
            }
        }
    }
}
