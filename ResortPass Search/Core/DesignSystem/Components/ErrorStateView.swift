import SwiftUI

struct ErrorStateView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: RPSpacing.m) {
            StateMessageView(
                systemImage: "wifi.exclamationmark",
                title: "Something went wrong",
                message: message
            )
            Button("Try Again", action: retry)
                .font(RPTypography.stateTitle)
                .buttonStyle(.borderedProminent)
                .tint(RPColor.accent)
                .padding(.top, RPSpacing.s)
        }
        .padding(RPSpacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ErrorStateView(message: "Unable to connect. Check your connection and try again.") {}
}
