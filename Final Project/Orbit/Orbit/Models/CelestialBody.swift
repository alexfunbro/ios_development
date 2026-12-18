import UIKit

/// Anything shown on a detail screen of the Space tab. `Planet` and `Moon` both conform.
protocol CelestialBody {
    var name: String { get }
    var summary: String { get }
    var radiusKm: Double { get }
    var colorHex: String { get }
    /// Multi-line facts text; each type decides which facts matter for it.
    var factsText: String { get }
}

// Shared behaviour is written once here instead of being copied into each type.
extension CelestialBody {
    var color: UIColor {
        UIColor(hex: colorHex)
    }

    var radiusText: String {
        "Radius: \(Formatters.number(radiusKm)) km"
    }
}
