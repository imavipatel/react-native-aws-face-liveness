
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
            return "Temporary AWS credentials are expired or close to expiry."
        case .invalidExpirationTimestamp:
            return "Credential expiration must be a valid Unix timestamp in milliseconds."
        }
    }
}

// MARK: - Temporary Credentials

struct AwsFaceLivenessTemporaryCredentials: AWSTemporaryCredentials {
    let accessKeyId: String
    let secretAccessKey: String
    let sessionToken: String
    let expiration: Date

    var isValidForLiveness: Bool {
        expiration.timeIntervalSinceNow > 60
    }
}

// MARK: - In-Memory Credential Manager

final class AwsFaceLivenessCredentialManager {
    static let shared = AwsFaceLivenessCredentialManager()

    private let lock = NSLock()
    private var activeCredentials: AwsFaceLivenessTemporaryCredentials?

    private init() {}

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

        guard expirationMilliseconds.isFinite,
              expirationMilliseconds > 0 else {
            throw AwsFaceLivenessCredentialError.invalidExpirationTimestamp
        }

        let expiryDate = Date(
            timeIntervalSince1970: expirationMilliseconds / 1_000
        )

        let newCredentials = AwsFaceLivenessTemporaryCredentials(
            accessKeyId: accessKeyId,
            secretAccessKey: secretAccessKey,
            sessionToken: sessionToken,
            expiration: expiryDate
        )

        guard newCredentials.isValidForLiveness else {
            throw AwsFaceLivenessCredentialError.credentialsExpiring
        }

        lock.lock()
        defer { lock.unlock() }

        activeCredentials = newCredentials
    }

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

    func resetCredentials() {
        lock.lock()
        defer { lock.unlock() }

        activeCredentials = nil
    }
}

// MARK: - AWS SDK Provider

struct AwsFaceLivenessCredentialProvider: AWSCredentialsProvider {
    func fetchAWSCredentials() async throws -> AWSCredentials {
        try AwsFaceLivenessCredentialManager.shared.currentCredentials()
    }
}
