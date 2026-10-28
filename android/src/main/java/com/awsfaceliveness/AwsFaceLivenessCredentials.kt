package com.awsfaceliveness

import aws.smithy.kotlin.runtime.time.Instant
import com.amplifyframework.auth.AWSCredentials
import com.amplifyframework.auth.AWSCredentialsProvider
import com.amplifyframework.auth.AWSTemporaryCredentials
import com.amplifyframework.auth.AuthException
import com.amplifyframework.core.Consumer
import java.time.Instant as JavaInstant

private const val MINIMUM_CREDENTIAL_LIFETIME_MS = 60_000L

internal object AwsFaceLivenessCredentials {

    @Volatile private var credentials: AWSTemporaryCredentials? = null

    @Synchronized
    fun update(
            accessKeyId: String,
            secretAccessKey: String,
            sessionToken: String,
            expirationMillis: Double
    ): Boolean {
        if (accessKeyId.isBlank() ||
                        secretAccessKey.isBlank() ||
                        sessionToken.isBlank() ||
                        !expirationMillis.isFinite() ||
                        expirationMillis <= 0 ||
                        expirationMillis > Long.MAX_VALUE.toDouble()
        ) {
            return false
        }

        val expirationMs = expirationMillis.toLong()
        val minimumValidUntilMs = System.currentTimeMillis() + MINIMUM_CREDENTIAL_LIFETIME_MS

        if (expirationMs <= minimumValidUntilMs) {
            return false
        }

        credentials =
                AWSTemporaryCredentials(
                        accessKeyId = accessKeyId,
                        secretAccessKey = secretAccessKey,
                        sessionToken = sessionToken,
                        expiration = Instant(JavaInstant.ofEpochMilli(expirationMs))
                )

        return true
    }

    @Synchronized
    fun current(): AWSTemporaryCredentials? {
        val current = credentials ?: return null

        val minimumValidUntil =
                Instant(
                        JavaInstant.ofEpochMilli(
                                System.currentTimeMillis() + MINIMUM_CREDENTIAL_LIFETIME_MS
                        )
                )

        if (current.expiration <= minimumValidUntil) {
            credentials = null
            return null
        }

        return current
    }

    @Synchronized
    fun clear() {
        credentials = null
    }

    fun hasValidCredentials(): Boolean = current() != null
}

internal class AwsFaceLivenessCredentialsProvider : AWSCredentialsProvider<AWSCredentials> {

    override fun fetchAWSCredentials(
            onSuccess: Consumer<AWSCredentials>,
            onError: Consumer<AuthException>
    ) {
        val current = AwsFaceLivenessCredentials.current()

        if (current != null) {
            onSuccess.accept(current)
        } else {
            onError.accept(
                    AuthException(
                            "Temporary AWS credentials are missing or expired.",
                            "Call setAwsAuthCredentials with valid temporary credentials before starting liveness."
                    )
            )
        }
    }
}
