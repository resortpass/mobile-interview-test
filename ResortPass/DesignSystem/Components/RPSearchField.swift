import SwiftUI

/// Search input with a leading slot that swaps between a magnifying glass and a
/// progress indicator — the "loading inside the search bar" treatment from the
/// brief — plus a clear button.
struct RPSearchField: View {
    @Binding var text: String
    let prompt: String
    var isLoading = false
    /// Owned by the parent screen so it can decide focus behavior (e.g. focus on appear).
    var focus: FocusState<Bool>.Binding

    var body: some View {
        HStack(spacing: RPSpacing.xs) {
            leadingIcon
                .frame(width: 22, height: 22)

            TextField(prompt, text: $text)
                .font(.rpBody)
                .focused(focus)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .accessibilityLabel("Search destinations")

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.rpTextTertiary)
                }
                .accessibilityLabel("Clear search text")
            }
        }
        .padding(.horizontal, RPSpacing.sm)
        .padding(.vertical, RPSpacing.sm)
        .background(Color.rpSurface, in: RoundedRectangle(cornerRadius: RPRadius.control))
        .overlay {
            RoundedRectangle(cornerRadius: RPRadius.control)
                .strokeBorder(Color.rpSeparator, lineWidth: 0.5)
        }
    }

    @ViewBuilder
    private var leadingIcon: some View {
        if isLoading {
            ProgressView()
                .controlSize(.small)
                .accessibilityLabel("Searching")
        } else {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.rpTextSecondary)
                .accessibilityHidden(true)
        }
    }
}
