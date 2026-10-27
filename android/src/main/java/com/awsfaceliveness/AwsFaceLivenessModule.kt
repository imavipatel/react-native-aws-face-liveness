package com.awsfaceliveness

import com.facebook.react.bridge.ReactApplicationContext

class AwsFaceLivenessModule(reactContext: ReactApplicationContext) :
  NativeAwsFaceLivenessSpec(reactContext) {

  override fun multiply(a: Double, b: Double): Double {
    return a * b
  }

  companion object {
    const val NAME = NativeAwsFaceLivenessSpec.NAME
  }
}
