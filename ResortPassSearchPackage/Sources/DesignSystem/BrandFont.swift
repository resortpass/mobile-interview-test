import CoreText
import Foundation
import SwiftUI

/// Bundled ResortPass font families registered through Core Text on first use.
public enum BrandFont: Sendable, Equatable {
    /// Serif display face used for large titles; Moulin provides only a Light face.
    case moulin
    /// Default sans-serif with Light, Regular, Medium, and Bold faces.
    case basetica

    /// Maps SwiftUI weights to the nearest bundled font face.
    func postScriptName(for weight: Font.Weight?) -> String {
        switch self {
        case .moulin:
            "Moulin-Light"
        case .basetica:
            switch weight {
            case .some(.ultraLight), .some(.thin), .some(.light):
                "Basetica-Light"
            case .none, .some(.regular):
                "Basetica-Regular"
            case .some(.medium), .some(.semibold):
                "Basetica-Medium"
            case .some(.bold), .some(.heavy), .some(.black):
                "Basetica-Bold"
            default:
                // Font.Weight is open-ended, so unnamed values fall back to regular.
                "Basetica-Regular"
            }
        }
    }
}

/// One-time process-wide registration of bundled fonts.
enum BrandFontRegistration {
    /// Thread-safe registration token touched before resolving a brand font.
    static let token: Void = {
        // Support both the copied Fonts directory and a flattened resource bundle.
        let urls = ["ttf", "otf"]
            .flatMap { ext in
                (Bundle.module.urls(forResourcesWithExtension: ext, subdirectory: "Fonts") ?? [])
                    + (Bundle.module.urls(forResourcesWithExtension: ext, subdirectory: nil) ?? [])
            }
        for url in urls {
            var error: Unmanaged<CFError>?
            guard !CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error),
                  let error = error?.takeRetainedValue()
            else { continue }
            // Already-registered/duplicate-name just mean another copy is live (previews, host app).
            let benignCodes = [CTFontManagerError.alreadyRegistered, .duplicatedName].map(\.rawValue)
            if !benignCodes.contains(CFErrorGetCode(error)) {
                assertionFailure("Font registration failed for \(url.lastPathComponent): \(error)")
            }
        }
    }()
}
