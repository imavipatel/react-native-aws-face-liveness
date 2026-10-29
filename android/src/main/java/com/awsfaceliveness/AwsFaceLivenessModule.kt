package com.awsfaceliveness

import android.content.Intent
import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.UiThreadUtil

class AwsFaceLivenessModule(reactContext: ReactApplicationContext) :
        NativeAwsFaceLivenessSpec(reactContext) {

  override fun setAwsAuthCredentials(
          accessKeyId: String,
          secretAccessKey: String,
          sessionToken: String,
          expiration: Double,
          promise: Promise
  ) {
    try {
      promise.resolve(
              AwsFaceLivenessCredentials.update(
                      accessKeyId = accessKeyId,
                      secretAccessKey = secretAccessKey,
                      sessionToken = sessionToken,
                      expirationMillis = expiration
              )
      )
    } catch (error: Exception) {
      promise.reject("INVALID_CREDENTIALS", "Unable to store temporary AWS credentials.", error)
    }
  }

  override fun clearAwsAuthCredentials() {
    AwsFaceLivenessCredentials.clear()
  }

  override fun start(
          sessionId: String,
          region: String,
          disableStartView: Boolean,
          promise: Promise
  ) {
    if (sessionId.isBlank() || region.isBlank()) {
      promise.reject("INVALID_CONFIGURATION", "Session ID and AWS region are required.")
      return
    }

    if (!AwsFaceLivenessCredentials.hasValidCredentials()) {
      promise.reject(
              "INVALID_CREDENTIALS",
              "Set valid temporary AWS credentials before starting liveness."
      )
      return
    }

    UiThreadUtil.runOnUiThread {
      if (!AwsFaceLivenessSessionManager.begin(promise)) {
        return@runOnUiThread
      }

      try {
        val intent =
                Intent(reactApplicationContext, AwsFaceLivenessActivity::class.java).apply {
                  putExtra(AwsFaceLivenessActivity.EXTRA_SESSION_ID, sessionId)
                  putExtra(AwsFaceLivenessActivity.EXTRA_REGION, region)
                  putExtra(AwsFaceLivenessActivity.EXTRA_DISABLE_START_VIEW, disableStartView)
                }

        val currentActivity = reactApplicationContext.currentActivity

        if (currentActivity != null) {
          currentActivity.startActivity(intent)
        } else {
          intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
          reactApplicationContext.startActivity(intent)
        }
      } catch (error: Exception) {
        AwsFaceLivenessSessionManager.fail(
                "PRESENTATION_ERROR",
                "Unable to open the face liveness screen.",
                error
        )
      }
    }
  }

  override fun cancel(promise: Promise) {
    UiThreadUtil.runOnUiThread {
      AwsFaceLivenessSessionManager.cancelFromJavaScript()
      promise.resolve(null)
    }
  }

  companion object {
    const val NAME = "AwsFaceLiveness"
  }
}
