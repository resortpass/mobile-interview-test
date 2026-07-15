import Foundation

/// Decodes an array, skipping elements that fail, so one malformed item
/// costs that item and not the whole screen.
nonisolated struct LossyDecodableArray<Element: Decodable>: Decodable {
    let elements: [Element]

    /// Raw payload count, including elements that failed to decode. Lets
    /// callers tell "the API returned nothing" apart from "the API
    /// returned things we couldn't read".
    let totalCount: Int

    private struct AnyDecodable: Decodable {}

    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        var elements: [Element] = []
        var totalCount = 0
        while !container.isAtEnd {
            totalCount += 1
            if let element = try? container.decode(Element.self) {
                elements.append(element)
            } else {
                // Consume the failed element so the container advances.
                _ = try? container.decode(AnyDecodable.self)
            }
        }
        self.elements = elements
        self.totalCount = totalCount
    }
}
