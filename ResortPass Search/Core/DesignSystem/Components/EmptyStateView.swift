import SwiftUI

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        StateMessageView(systemImage: systemImage, title: title, message: message)
            .padding(RPSpacing.xxl)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    EmptyStateView(
        systemImage: "magnifyingglass",
        title: "No results",
        message: "We couldn't find any places matching \"Miamiii\"."
    )
}
