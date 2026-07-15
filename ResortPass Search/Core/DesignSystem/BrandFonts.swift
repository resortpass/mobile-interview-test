import CoreText
import Foundation

/// Registers bundled font files at runtime rather than via the Info.plist
/// `UIAppFonts` key, because the project uses Xcode's generated plist.
enum BrandFonts {
    static func registerAll() {
        let urls = ["otf", "ttf"].flatMap {
            Bundle.main.urls(forResourcesWithExtension: $0, subdirectory: nil) ?? []
        }
        for url in urls {
            // Failure (e.g. already registered) is fine — typography
            // tokens fall back to system fonts.
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
