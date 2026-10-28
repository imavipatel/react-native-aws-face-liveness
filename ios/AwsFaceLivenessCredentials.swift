
import AWSPluginsCore
import Foundation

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

struct AwsFaceLivenessTemporaryCredentials: AWSTemporaryCredentials {
    let accessKeyId: String
    let secretAccessKey: String
    let sessionToken: String
    let expiration: Date

    var isValidForLiveness: Bool {
        expiration.timeIntervalSinceNow > 60
    }
}

@objc(AwsFaceLivenessCredentialManager)
public final class AwsFaceLivenessCredentialManager: NSObject {
    @objc public static let shared = AwsFaceLivenessCredentialManager()

    private let lock = NSLock()
    private var activeCredentials: AwsFaceLivenessTemporaryCredentials?

    private override init() {
        super.init()
    }

    @objc(
        updateCredentialsWithAccessKeyId:
        secretAccessKey:
        sessionToken:
        expirationMilliseconds:
        error:
    )
    public func updateCredentials(
        accessKeyId: String,
        secretAccessKey: String,
        sessionToken: String,
        expirationMilliseconds: Double,
        error: NSErrorPointer
    ) {
        do {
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

            let expirationDate = Date(
                timeIntervalSince1970: expirationMilliseconds / 1_000
            )

            let credentials = AwsFaceLivenessTemporaryCredentials(
                accessKeyId: accessKeyId,
                secretAccessKey: secretAccessKey,
                sessionToken: sessionToken,
                expiration: expirationDate
            )

            guard credentials.isValidForLiveness else {
                throw AwsFaceLivenessCredentialError.credentialsExpiring
            }

            lock.lock()
            activeCredentials = credentials
            lock.unlock()
        } catch let caughtError {
            error?.pointee = caughtError as NSError
        }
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

    @objc(resetCredentials)
    public func resetCredentials() {
        lock.lock()
        activeCredentials = nil
        lock.unlock()
    }
    
    private func errorPointerAssign(
        _ caughtError: Error,
        to errorPointer: NSErrorPointer
    ) {
        errorPointer?.pointee = caughtError as NSError
    }
}

struct AwsFaceLivenessCredentialProvider: AWSCredentialsProvider {
    func fetchAWSCredentials() async throws -> AWSCredentials {
        try AwsFaceLivenessCredentialManager.shared.currentCredentials()
    }
}
