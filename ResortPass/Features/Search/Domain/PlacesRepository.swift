/// Data-access boundary for place autocomplete.
///
/// View models depend on this protocol only; the live implementation talks to
/// the ResortPass API, and tests substitute a scriptable stub.
nonisolated protocol PlacesRepository: Sendable {
    /// Returns autocomplete suggestions for a free-text search term.
    func places(matching term: String) async throws -> [Place]
}
