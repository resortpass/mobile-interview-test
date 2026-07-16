import Dependencies
import Foundation
import Models
import ResortPassSearchAPIClient
import Services
import Testing

/// Decodes a committed fixture through the generated API types.
private func fixture(_ name: String) throws -> [ResortPassSearchAPIClient.Place] {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json"))
    return try JSONDecoder().decode([ResortPassSearchAPIClient.Place].self, from: Data(contentsOf: url))
}

/// Runs live place mapping with APIClient stubbed.
private func autocomplete(fixtureNamed name: String) async throws -> [Models.Place] {
    try await withDependencies {
        $0.apiClient.autocompletePlaces = { _ in try fixture(name) }
    } operation: {
        try await PlacesService.liveValue.autocomplete(terms: "unused")
    }
}

struct PlacesServiceTests {
    @Test
    func washResultsSurviveTheDomainMapping() async throws {
        let places = try await autocomplete(fixtureNamed: "autocomplete-wash")
        #expect(places.count == 10)
        #expect(places.map(\.name).contains("Washington, District of Columbia"))
    }

    @Test
    func mapsUsableCoordinateShapesAndDropsMissingCoordinates() async throws {
        let places = try await autocomplete(fixtureNamed: "autocomplete-edge-cases")
        let rutherford = try #require(places.first { $0.name == "Rutherford, California" })
        #expect(rutherford.latitude == 38.4591012)
        #expect(rutherford.longitude == -122.4225638)
        #expect(places.map(\.name) == [
            "Rutherford, California",
            "Xeno Hotel Boutique, An Adults Only Resort",
            "Yukon",
        ])
    }
}
