
import FaceLiveness
import SwiftUI

struct AwsFaceLivenessContainerView: View {
    let sessionId: String
    let region: String
    let onComplete: () -> Void
    let onError: (Error) -> Void
    let onCancel: () -> Void

    @State private var isPresented = true

    var body: some View {
        Group {
            if isPresented {
                FaceLivenessDetectorView(
                    sessionID: sessionId,
                    credentialsProvider: AwsFaceLivenessCredentialProvider(),
                    region: region,
                    disableStartView: false,
                    challengeOptions: ChallengeOptions(),
                    isPresented: $isPresented,
                    onCompletion: { result in
                        switch result {
                        case .success:
                            onComplete()

                        case .failure(let error):
                            onError(error)
                        }
                    }
                )
            } else {
                Color.clear
            }
        }
        .onChange(of: isPresented) { presented in
            if !presented {
                onCancel()
            }
        }
    }
}
