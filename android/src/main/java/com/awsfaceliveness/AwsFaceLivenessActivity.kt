package com.awsfaceliveness

import android.Manifest
import android.content.pm.PackageManager
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.OnBackPressedCallback
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.material3.MaterialTheme
import androidx.core.content.ContextCompat
import com.amplifyframework.ui.liveness.ui.FaceLivenessDetector

internal class AwsFaceLivenessActivity : ComponentActivity() {

    private var sessionId: String = ""
    private var region: String = ""
    private var disableStartView: Boolean = false
    private var finished = false

    private val cameraPermissionLauncher =
            registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
                if (granted) {
                    showLiveness()
                } else {
                    finishWithError(
                            "CAMERA_PERMISSION_DENIED",
                            "Camera permission is required for face liveness."
                    )
                }
            }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        sessionId = intent.getStringExtra(EXTRA_SESSION_ID).orEmpty()
        region = intent.getStringExtra(EXTRA_REGION).orEmpty()
        disableStartView = intent.getBooleanExtra(EXTRA_DISABLE_START_VIEW, false)

        AwsFaceLivenessSessionManager.attachActivity(this)

        onBackPressedDispatcher.addCallback(
                this,
                object : OnBackPressedCallback(true) {
                    override fun handleOnBackPressed() {
                        finishWithError("USER_CANCELLED", "The user cancelled face liveness.")
                    }
                }
        )

        if (sessionId.isBlank() || region.isBlank()) {
            finishWithError("INVALID_CONFIGURATION", "Session ID and AWS region are required.")
            return
        }

        if (!AwsFaceLivenessCredentials.hasValidCredentials()) {
            finishWithError(
                    "INVALID_CREDENTIALS",
                    "Temporary AWS credentials are missing or expired."
            )
            return
        }

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) ==
                        PackageManager.PERMISSION_GRANTED
        ) {
            showLiveness()
        } else {
            cameraPermissionLauncher.launch(Manifest.permission.CAMERA)
        }
    }

    private fun showLiveness() {
        if (finished || isFinishing) return

        setContent {
            MaterialTheme {
                FaceLivenessDetector(
                        sessionId = sessionId,
                        region = region,
                        disableStartView = disableStartView,
                        credentialsProvider = AwsFaceLivenessCredentialsProvider(),
                        onComplete = {
                            if (!finished) {
                                finished = true
                                AwsFaceLivenessSessionManager.complete(sessionId)
                                finish()
                            }
                        },
                        onError = { error ->
                            val code =
                                    when {
                                        error.javaClass.simpleName.contains(
                                                "UserCancelled",
                                                ignoreCase = true
                                        ) -> "USER_CANCELLED"
                                        error.javaClass.simpleName.contains(
                                                "CameraPermissionDenied",
                                                ignoreCase = true
                                        ) -> "CAMERA_PERMISSION_DENIED"
                                        else -> "SDK_ERROR"
                                    }

                            finishWithError(code, error.message ?: "Face liveness failed.")
                        }
                )
            }
        }
    }

    private fun finishWithError(code: String, message: String, error: Throwable? = null) {
        if (finished) return

        finished = true
        AwsFaceLivenessSessionManager.fail(code, message, error)
        finish()
    }

    companion object {
        const val EXTRA_SESSION_ID = "com.awsfaceliveness.SESSION_ID"

        const val EXTRA_REGION = "com.awsfaceliveness.REGION"

        const val EXTRA_DISABLE_START_VIEW = "com.awsfaceliveness.DISABLE_START_VIEW"
    }
}
