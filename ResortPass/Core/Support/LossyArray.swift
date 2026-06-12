import Foundation

/// Decodes an array while skipping elements that fail to decode, instead of
/// failing the entire payload.
///
/// Search and listing responses degrade gracefully when the backend ships one
/// malformed item: the user still sees every valid result.
nonisolated struct LossyArray<Element: Decodable & Sendable>: Decodable, Sendable {
    private(set) var elements: [Element]

    init(_ elements: [Element]) {
        self.elements = elements
    }

    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        var decoded: [Element] = []
        while !container.isAtEnd {
            if let element = try? container.decode(Element.self) {
                decoded.append(element)
            } else {
                // Consume and discard the malformed element so the container's
                // index still advances and the loop terminates.
                _ = try? container.decode(DiscardedValue.self)
            }
        }
        elements = decoded
    }

    /// Successfully "decodes" any JSON value without reading it.
    private struct DiscardedValue: Decodable {
        init(from decoder: Decoder) throws {}
    }
}
