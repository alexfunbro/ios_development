import UIKit

/// A planet with its orbital elements (NASA/JPL "Approximate Positions of the Planets", J2000).
/// A struct: it is plain data with no identity and no inheritance.
struct Planet: CelestialBody, Decodable {
    let name: String
    let summary: String
    let radiusKm: Double
    let colorHex: String
    let orbitalPeriodDays: Double

    // Orbital elements
    let semiMajorAxisAU: Double          // average distance from the Sun
    let eccentricity: Double             // how stretched the orbit is (0 = circle)
    let meanLongitudeJ2000: Double       // degrees, on 1 Jan 2000
    let meanLongitudeRate: Double        // degrees per century
    let longitudeOfPerihelion: Double    // degrees

    let moons: [Moon]

    var factsText: String {
        """
        \(radiusText)
        Year: \(Formatters.number(orbitalPeriodDays)) Earth days
        Distance from Sun: \(Formatters.number(semiMajorAxisAU)) AU
        """
    }

    /// Size of the dot on the solar system map. Real sizes differ too much, so we compress them.
    var displayRadius: CGFloat {
        let scaled = 3 + 2 * log2(radiusKm / 2_000 + 1)
        return CGFloat(min(max(scaled, 4), 11))
    }
}

// MARK: - Orbit calculation

extension Planet {

    /// Angle of the planet around the Sun (radians) on the given date.
    /// 1. Mean longitude grows at a constant speed since the year 2000.
    /// 2. Kepler's equation turns it into the real position on the ellipse.
    func heliocentricLongitude(on date: Date) -> Double {
        let julianDate = date.timeIntervalSince1970 / 86_400 + 2_440_587.5
        let centuriesSinceJ2000 = (julianDate - 2_451_545.0) / 36_525

        let meanLongitude = meanLongitudeJ2000 + meanLongitudeRate * centuriesSinceJ2000
        let meanAnomalyDegrees = (meanLongitude - longitudeOfPerihelion)
            .truncatingRemainder(dividingBy: 360)
        let meanAnomaly = meanAnomalyDegrees * .pi / 180

        // Kepler's equation E - e·sin(E) = M, solved with a few Newton steps.
        var eccentricAnomaly = meanAnomaly
        for _ in 0..<6 {
            let delta = eccentricAnomaly - eccentricity * sin(eccentricAnomaly) - meanAnomaly
            eccentricAnomaly -= delta / (1 - eccentricity * cos(eccentricAnomaly))
        }

        let trueAnomaly = 2 * atan2(
            sqrt(1 + eccentricity) * sin(eccentricAnomaly / 2),
            sqrt(1 - eccentricity) * cos(eccentricAnomaly / 2)
        )
        return trueAnomaly + longitudeOfPerihelion * .pi / 180
    }
}
