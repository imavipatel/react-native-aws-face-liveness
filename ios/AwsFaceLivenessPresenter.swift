
import Foundation
import React
import SwiftUI
import UIKit

@objc(AwsFaceLivenessPresenter)
public final class AwsFaceLivenessPresenter: NSObject {
    private static var hostingController: UIHostingController<AnyView>?
    private static var pendingResolve: RCTPromiseResolveBlock?
    private static var pendingReject: RCTPromiseRejectBlock?
    private static var activeSessionId: String?

    @objc(startWithSessionId:region:disableStartView:resolve:reject:)
    public static func start(
        sessionId: String,
        region: String,
        disableStartView: Bool,
        resolve: @escaping RCTPromiseResolveBlock,
        reject: @escaping RCTPromiseRejectBlock
    ) {
        DispatchQueue.main.async {
            guard hostingController == nil else {
                reject("BUSY", "A face liveness session is already active.", nil)
                return
            }

            do {
                _ = try AwsFaceLivenessCredentialManager.shared.currentCredentials()
            } catch {
                reject(
                    "INVALID_CREDENTIALS",
                    error.localizedDescription,
                    error as NSError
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

            activeSessionId = sessionId
            pendingResolve = resolve
            pendingReject = reject

            let view = AwsFaceLivenessContainerView(
                sessionId: sessionId,
                region: region,
                disableStartView: disableStartView,
                onComplete: {
                    finishSuccessfully()
                },
                onError: { error in
                    print("[AwsFaceLiveness] SDK error: \(error)")
                    print("[AwsFaceLiveness] Error details: \(error.localizedDescription)")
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

            let controller = UIHostingController(rootView: AnyView(view))
            controller.modalPresentationStyle = .fullScreen
            hostingController = controller

            presenter.present(controller, animated: true)
        }
    }

    @objc(cancel)
    public static func cancel() {
        DispatchQueue.main.async {
            guard pendingReject != nil else {
                hostingController?.dismiss(animated: true)
                clearPendingSession()
                return
            }

            finishWithError(
                code: "USER_CANCELLED",
                message: "Face liveness was cancelled.",
                error: nil
            )
        }
    }

    private static func finishSuccessfully() {
        DispatchQueue.main.async {
            guard let sessionId = activeSessionId else {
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
                let data = try? JSONSerialization.data(withJSONObject: result),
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
            let controller = hostingController

            clearPendingSession()

            if let controller {
                controller.dismiss(animated: true) {
                    resolve?(json)
                }
            } else {
                resolve?(json)
            }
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

            let nsError = error as NSError?
            if let controller, controller.presentingViewController != nil {
                controller.dismiss(animated: true) {
                    reject?(code, message, nsError)
                }
            } else {
                reject?(code, message, nsError)
            }
        }
    }

    private static func clearPendingSession() {
        hostingController = nil
        pendingResolve = nil
        pendingReject = nil
        activeSessionId = nil
    }

    private static func topViewController(
        from controller: UIViewController? = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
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
