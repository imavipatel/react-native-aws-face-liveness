package com.awsfaceliveness

import com.facebook.react.BaseReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.module.model.ReactModuleInfo
import com.facebook.react.module.model.ReactModuleInfoProvider

class AwsFaceLivenessPackage : BaseReactPackage() {

  override fun getModule(name: String, reactContext: ReactApplicationContext): NativeModule? {
    return if (name == AwsFaceLivenessModule.NAME) {
      AwsFaceLivenessModule(reactContext)
    } else {
      null
    }
  }

  override fun getReactModuleInfoProvider() = ReactModuleInfoProvider {
    mapOf(
            AwsFaceLivenessModule.NAME to
                    ReactModuleInfo(
                            name = AwsFaceLivenessModule.NAME,
                            className = AwsFaceLivenessModule::class.java.name,
                            canOverrideExistingModule = false,
                            needsEagerInit = false,
                            isCxxModule = false,
                            isTurboModule = true
                    )
    )
  }
}
