import SwiftUI

struct SearchBar: View {
    @Binding var text: String
    let isLoading: Bool
    var placeholder: String = "Search city or hotel"

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Group {
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(AppColors.secondaryText)
                }
            }
            .frame(width: 20, height: 20)

            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .font(AppTypography.body)
                .submitLabel(.search)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColors.secondaryText)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, AppSpacing.sm)
        .padding(.vertical, AppSpacing.xs + 2)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: AppRadius.md))
    }
}
