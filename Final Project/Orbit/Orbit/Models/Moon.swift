import Foundation

struct Moon: CelestialBody, Decodable {
    let name: String
    let summary: String
    let radiusKm: Double
    let colorHex: String
    let orbitalPeriodDays: Double
    let distanceKm: Double

    var factsText: String {
        """
        \(radiusText)
        One orbit: \(Formatters.number(orbitalPeriodDays)) days
        Distance from planet: \(Formatters.number(distanceKm)) km
        """
    }

    /// Short line for the moons list.
    var shortFacts: String {
        "\(Formatters.number(radiusKm)) km radius · \(Formatters.number(orbitalPeriodDays)) days per orbit"
    }
}
