import Foundation

/// Loads planets and moons from the local SolarSystem.json file in the app bundle.
/// Orbits don't change, so no network is needed for this tab.
enum SolarSystemCatalog {

    static func loadPlanets() -> [Planet] {
        guard let url = Bundle.main.url(forResource: "SolarSystem", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let planets = try? JSONDecoder().decode([Planet].self, from: data) else {
            return []
        }
        return planets
    }
}
