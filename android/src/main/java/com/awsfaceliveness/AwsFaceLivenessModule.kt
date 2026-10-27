package com.awsfaceliveness

import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext

class AwsFaceLivenessModule(reactContext: ReactApplicationContext) :
        NativeAwsFaceLivenessSpec(reactContext) {

  override fun setAwsAuthCredentials(
          accessKeyId: String,
          secretAccessKey: String,
          sessionToken: String,
          expiration: Double,
          promise: Promise
  ) {
    if (accessKeyId.isBlank() ||
                    secretAccessKey.isBlank() ||
                    sessionToken.isBlank() ||
                    expiration <= System.currentTimeMillis()
    ) {
      promise.resolve(false)
      return
    }

    // Temporary validation only.
    // Securely store credentials when integrating the AWS SDK.
    promise.resolve(true)
  }

  override fun clearAwsAuthCredentials() {
    // TODO: Clear credentials when native credential storage is implemented.
  }

  override fun start(sessionId: String, region: String, promise: Promise) {
    if (sessionId.isBlank() || region.isBlank()) {
      promise.reject("INVALID_CONFIGURATION", "Session ID and AWS region are required.")
      return
    }

    // AWS Face Liveness SDK integration will go here.
    promise.reject("SDK_NOT_IMPLEMENTED", "AWS Face Liveness SDK has not been integrated yet.")
  }

  override fun cancel(promise: Promise) {
    // TODO: Cancel the active liveness session when implemented.
    promise.resolve(null)
  }

  companion object {
    const val NAME = "AwsFaceLiveness"
  }
}
