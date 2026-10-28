
import AWSPluginsCore
import Foundation

// MARK: - Credential Errors

enum AwsFaceLivenessCredentialError: LocalizedError {
    case credentialsUnavailable
    case credentialsExpiring
    case invalidExpirationTimestamp

    var errorDescription: String? {
        switch self {
        case .credentialsUnavailable:
            return "Temporary AWS credentials are unavailable."

        case .credentialsExpiring:
            return "Temporary AWS credentials are expired or expire within 60 seconds."

        case .invalidExpirationTimestamp:
            return "Expiration must be a valid Unix timestamp in milliseconds."
        }
    }
}

// MARK: - AWS Temporary Credentials

struct AwsFaceLivenessTemporaryCredentials: AWSTemporaryCredentials {
    let accessKeyId: String
    let secretAccessKey: String
    let sessionToken: String
    let expiration: Date

    var isValidForLiveness: Bool {
        expiration.timeIntervalSinceNow > 60
    }
}

// MARK: - Credential Manager

@objc(AwsFaceLivenessCredentialManager)
final class AwsFaceLivenessCredentialManager: NSObject {

    @objc static let shared = AwsFaceLivenessCredentialManager()

    private let lock = NSLock()
    private var activeCredentials: AwsFaceLivenessTemporaryCredentials?

    private override init() {
        super.init()
    }

    /// Validates and stores temporary credentials in memory.
    ///
    /// expirationMilliseconds must be Unix time in milliseconds.
    @objc(
        updateCredentialsWithAccessKeyId:
        secretAccessKey:
        sessionToken:
        expirationMilliseconds:
        error:
    )
    func updateCredentials(
        accessKeyId: String,
        secretAccessKey: String,
        sessionToken: String,
        expirationMilliseconds: Double
    ) throws {
        guard
            !accessKeyId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
            !secretAccessKey.isEmpty,
            !sessionToken.isEmpty
        else {
            throw AwsFaceLivenessCredentialError.credentialsUnavailable
        }

        guard
            expirationMilliseconds.isFinite,
            expirationMilliseconds > 0
        else {
            throw AwsFaceLivenessCredentialError.invalidExpirationTimestamp
        }

        let expirationDate = Date(
            timeIntervalSince1970: expirationMilliseconds / 1_000
        )

        let newCredentials = AwsFaceLivenessTemporaryCredentials(
            accessKeyId: accessKeyId,
            secretAccessKey: secretAccessKey,
            sessionToken: sessionToken,
            expiration: expirationDate
        )

        guard newCredentials.isValidForLiveness else {
            throw AwsFaceLivenessCredentialError.credentialsExpiring
        }

        lock.lock()
        defer { lock.unlock() }

        activeCredentials = newCredentials
    }

    /// Returns the active credentials if they remain valid.
    func currentCredentials() throws -> AwsFaceLivenessTemporaryCredentials {
        lock.lock()
        defer { lock.unlock() }

        guard let credentials = activeCredentials else {
            throw AwsFaceLivenessCredentialError.credentialsUnavailable
        }

        guard credentials.isValidForLiveness else {
            activeCredentials = nil
            throw AwsFaceLivenessCredentialError.credentialsExpiring
        }

        return credentials
    }

    /// Clears the stored credentials.
    @objc(resetCredentials)
    func resetCredentials() {
        lock.lock()
        defer { lock.unlock() }

        activeCredentials = nil
    }
}

// MARK: - AWS Credentials Provider

struct AwsFaceLivenessCredentialProvider: AWSCredentialsProvider {

    func fetchAWSCredentials() async throws -> AWSCredentials {
        try AwsFaceLivenessCredentialManager.shared.currentCredentials()
    }
}
