//
//  HighlightedText.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// A name with the part that matched emphasised, as the suggestion list draws it. The match is
/// found case- and diacritic-insensitively, so "miami" still emphasises "Miami".
public struct HighlightedText: View {

    private let text: String
    private let match: String

    public init(_ text: String, match: String) {
        self.text = text
        self.match = match
    }

    public var body: some View {
        composed
            .foregroundStyle(Palette.textPrimary)
    }

    private var composed: Text {
        let term = match.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty,
              let range = text.range(of: term, options: [.caseInsensitive, .diacriticInsensitive]) else {
            return Text(text).font(Typography.rowTitle)
        }
        return Text(text[..<range.lowerBound]).font(Typography.rowTitle)
            + Text(text[range]).font(Typography.rowTitleMatched)
            + Text(text[range.upperBound...]).font(Typography.rowTitle)
    }
}

#if DEBUG
struct HighlightedText_Previews: PreviewProvider {

    static var previews: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            HighlightedText("Miami, FL", match: "Miami")
            HighlightedText("Miami Airport Marriott", match: "mia")
            HighlightedText("St. George's, Grenada", match: "george")
            HighlightedText("Sao Paulo, Brazil", match: "sào")
            HighlightedText("Newport Beach, CA", match: "")
            HighlightedText("Austin, TX", match: "zzz")
        }
        .padding(Spacing.large)
        .previewLayout(.sizeThatFits)
        .previewDisplayName("Every kind of match")
    }
}

#endif
