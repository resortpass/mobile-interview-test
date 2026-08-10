//
//  CurrencyFormatting.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models

extension Currency {

    /// Formats a price for the reader's locale: `$75` in the US, `75 $US` in France, `¥1,200` in
    /// Japan. Where the symbol goes, which separator groups the digits and whether a space sits
    /// between them are the formatter's business — gluing `symbol` onto a number gets all three
    /// wrong outside en-US.
    ///
    /// Falls back to the symbol the API sent when it names no ISO code, which is the only case
    /// where there is nothing better to do.
    func format(_ amount: Double, locale: Locale = .autoupdatingCurrent) -> String {
        guard let isoCode, !isoCode.isEmpty else {
            return symbol + amount.formatted(.number.precision(.fractionLength(0)).locale(locale))
        }
        return amount.formatted(.currency(code: isoCode).precision(.fractionLength(0)).locale(locale))
    }
}
