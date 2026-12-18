import UIKit

/// Draws the Sun, the orbits and the planets for a given date. Tapping a planet calls `onPlanetTap`.
/// Distances are not to scale (Neptune would be 80× farther than Mercury), only the angles are real.
final class SolarSystemView: UIView {

    var planets: [Planet] = [] {
        didSet { setNeedsDisplay() }
    }

    var date = Date() {
        didSet { setNeedsDisplay() }
    }

    /// Closure the view calls when a planet is tapped; the controller decides what happens.
    var onPlanetTap: ((Planet) -> Void)?

    /// Where each planet was drawn last time, used to find which one was tapped.
    private var planetCenters: [(planet: Planet, center: CGPoint)] = []

    private let sunRadius: CGFloat = 14
    private let edgeInset: CGFloat = 28
    private let tapRadius: CGFloat = 26

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    private func setUp() {
        contentMode = .redraw
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)
    }

    // MARK: - Drawing

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let maxRadius = min(bounds.width, bounds.height) / 2 - edgeInset
        planetCenters = []

        // Sun
        UIColor.systemYellow.setFill()
        context.fillEllipse(in: circleRect(center: center, radius: sunRadius))

        for (index, planet) in planets.enumerated() {
            // Orbits are evenly spaced between the Sun and the edge of the view.
            let step = CGFloat(index + 1) / CGFloat(planets.count)
            let orbitRadius = sunRadius + 10 + (maxRadius - sunRadius - 10) * step

            UIColor.secondaryLabel.withAlphaComponent(0.35).setStroke()
            context.setLineWidth(1)
            context.strokeEllipse(in: circleRect(center: center, radius: orbitRadius))

            // Real angle from the orbit calculation. Minus sin because screen Y grows downwards.
            let angle = planet.heliocentricLongitude(on: date)
            let position = CGPoint(
                x: center.x + orbitRadius * CGFloat(cos(angle)),
                y: center.y - orbitRadius * CGFloat(sin(angle))
            )

            planet.color.setFill()
            context.fillEllipse(in: circleRect(center: position, radius: planet.displayRadius))
            drawName(planet.name, near: position, offset: planet.displayRadius + 3)

            planetCenters.append((planet, position))
        }
    }

    private func circleRect(center: CGPoint, radius: CGFloat) -> CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }

    private func drawName(_ name: String, near point: CGPoint, offset: CGFloat) {
        let text = name as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .medium),
            .foregroundColor: UIColor.secondaryLabel
        ]
        let size = text.size(withAttributes: attributes)
        // Put the name on the right of the planet, or on the left if it would go off screen.
        let fitsOnRight = point.x + offset + size.width <= bounds.maxX
        let x = fitsOnRight ? point.x + offset : point.x - offset - size.width
        text.draw(at: CGPoint(x: x, y: point.y - size.height / 2), withAttributes: attributes)
    }

    // MARK: - Tap handling

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        let location = gesture.location(in: self)
        let nearest = planetCenters.min { first, second in
            distance(first.center, location) < distance(second.center, location)
        }
        guard let nearest, distance(nearest.center, location) <= tapRadius else { return }
        onPlanetTap?(nearest.planet)
    }

    private func distance(_ first: CGPoint, _ second: CGPoint) -> CGFloat {
        hypot(first.x - second.x, first.y - second.y)
    }
}
