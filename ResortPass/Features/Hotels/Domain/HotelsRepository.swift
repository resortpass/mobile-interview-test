/// Data-access boundary for hotel listings.
nonisolated protocol HotelsRepository: Sendable {
    /// Returns hotels offering day passes near a coordinate.
    func hotels(near coordinate: Coordinate) async throws -> [Hotel]
}
