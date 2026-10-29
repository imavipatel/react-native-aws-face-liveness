
import FaceLiveness
import SwiftUI

struct AwsFaceLivenessContainerView: View {
    let sessionId: String
    let region: String
    let disableStartView: Bool
    let onComplete: () -> Void
    let onError: (Error) -> Void
    let onCancel: () -> Void

    @State private var isPresented = true
    @State private var didFinish = false

    var body: some View {
        Group {
            if isPresented {
                FaceLivenessDetectorView(
                    sessionID: sessionId,
                    credentialsProvider: AwsFaceLivenessCredentialProvider(),
                    region: region,
                    disableStartView: disableStartView,
                    challengeOptions: ChallengeOptions(),
                    isPresented: $isPresented,
                    onCompletion: handleCompletion
                )
            } else {
                Color.clear
            }
        }
        .onChange(of: isPresented) { presented in
            guard !presented, !didFinish else {
                return
            }

            didFinish = true
            onCancel()
        }
    }

    private func handleCompletion(
        _ result: Result<Void, FaceLivenessDetectionError>
    ) {
        guard !didFinish else {
            return
        }

        didFinish = true

        switch result {
        case .success:
            onComplete()

        case .failure(let error):
            onError(error)
        }
    }
}
