
import Foundation
import React
import SwiftUI
import UIKit

@objc(AwsFaceLivenessPresenter)
final class AwsFaceLivenessPresenter: NSObject {

    private static var hostingController: UIHostingController<AnyView>?
    private static var pendingResolve: RCTPromiseResolveBlock?
    private static var pendingReject: RCTPromiseRejectBlock?
    private static var sessionId: String?

    // MARK: - Start Liveness

    @objc(startWithSessionId:region:resolve:reject:)
    static func start(
        sessionId: String,
        region: String,
        resolve: @escaping RCTPromiseResolveBlock,
        reject: @escaping RCTPromiseRejectBlock
    ) {
        DispatchQueue.main.async {
            guard hostingController == nil else {
                reject(
                    "BUSY",
                    "A face liveness session is already active.",
                    nil
                )
                return
            }

            do {
                _ = try AwsFaceLivenessCredentialManager.shared
                    .currentCredentials()
            } catch {
                reject(
                    "INVALID_CREDENTIALS",
                    error.localizedDescription,
                    error
                )
                return
            }

            guard let presenter = topViewController() else {
                reject(
                    "PRESENTATION_ERROR",
                    "Unable to present the face liveness screen.",
                    nil
                )
                return
            }

            self.sessionId = sessionId
            pendingResolve = resolve
            pendingReject = reject

            let view = AwsFaceLivenessContainerView(
                sessionId: sessionId,
                region: region,
                onComplete: {
                    finishSuccessfully()
                },
                onError: { error in
                    finishWithError(
                        code: "SDK_ERROR",
                        message: error.localizedDescription,
                        error: error
                    )
                },
                onCancel: {
                    finishWithError(
                        code: "USER_CANCELLED",
                        message: "The user cancelled face liveness.",
                        error: nil
                    )
                }
            )

            let controller = UIHostingController(
                rootView: AnyView(view)
            )

            controller.modalPresentationStyle = .fullScreen
            hostingController = controller

            presenter.present(controller, animated: true)
        }
    }

    // MARK: - Cancel Liveness

    @objc(cancel)
    static func cancel() {
        DispatchQueue.main.async {
            finishWithError(
                code: "USER_CANCELLED",
                message: "Face liveness was cancelled.",
                error: nil
            )
        }
    }

    // MARK: - Completion

    private static func finishSuccessfully() {
        DispatchQueue.main.async {
            guard let sessionId else {
                finishWithError(
                    code: "SESSION_ERROR",
                    message: "The active session ID is unavailable.",
                    error: nil
                )
                return
            }

            let result: [String: Any] = [
                "sessionId": sessionId,
                "completed": true
            ]

            guard
                let data = try? JSONSerialization.data(
                    withJSONObject: result
                ),
                let json = String(data: data, encoding: .utf8)
            else {
                finishWithError(
                    code: "SESSION_ERROR",
                    message: "Unable to encode the liveness result.",
                    error: nil
                )
                return
            }

            let resolve = pendingResolve

            clearPendingSession()

            resolve?(json)
        }
    }

    private static func finishWithError(
        code: String,
        message: String,
        error: Error?
    ) {
        DispatchQueue.main.async {
            let reject = pendingReject
            let controller = hostingController

            clearPendingSession()

            if let controller, controller.presentingViewController != nil {
                controller.dismiss(animated: true)
            }

            reject?(code, message, error)
        }
    }

    private static func clearPendingSession() {
        hostingController = nil
        pendingResolve = nil
        pendingReject = nil
        sessionId = nil
    }

    // MARK: - View Controller Lookup

    private static func topViewController(
        from controller: UIViewController? = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }?
            .rootViewController
    ) -> UIViewController? {

        if let presented = controller?.presentedViewController {
            return topViewController(from: presented)
        }

        if let navigation = controller as? UINavigationController {
            return topViewController(from: navigation.visibleViewController)
        }

        if let tab = controller as? UITabBarController {
            return topViewController(from: tab.selectedViewController)
        }

        return controller
    }
}
