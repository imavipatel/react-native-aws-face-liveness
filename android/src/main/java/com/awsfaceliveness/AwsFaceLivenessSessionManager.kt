package com.awsfaceliveness

import com.facebook.react.bridge.Promise
import org.json.JSONObject

internal object AwsFaceLivenessSessionManager {
    private var pendingPromise: Promise? = null
    private var activeActivity: AwsFaceLivenessActivity? = null
    private var settled = false

    @Synchronized
    fun begin(promise: Promise): Boolean {
        if (pendingPromise != null) {
            promise.reject("BUSY", "A face liveness session is already active.")
            return false
        }

        pendingPromise = promise
        settled = false
        return true
    }

    @Synchronized
    fun attachActivity(activity: AwsFaceLivenessActivity) {
        activeActivity = activity
    }

    fun complete(sessionId: String) {
        val promise: Promise

        synchronized(this) {
            if (settled) return
            settled = true

            promise = pendingPromise ?: return
            pendingPromise = null
            activeActivity = null
        }

        promise.resolve(JSONObject().put("sessionId", sessionId).put("completed", true).toString())
    }

    fun fail(code: String, message: String, error: Throwable? = null) {
        val promise: Promise

        synchronized(this) {
            if (settled) return
            settled = true

            promise = pendingPromise ?: return
            pendingPromise = null
            activeActivity = null
        }

        promise.reject(code, message, error)
    }

    fun cancelFromJavaScript() {
        val activity: AwsFaceLivenessActivity?

        synchronized(this) { activity = activeActivity }

        fail("USER_CANCELLED", "Face liveness was cancelled.")

        activity?.finish()
    }
}
