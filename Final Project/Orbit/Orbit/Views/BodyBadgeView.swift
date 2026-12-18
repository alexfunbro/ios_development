import UIKit

/// A colored circle that stands for a planet or a moon on the detail screens.
final class BodyBadgeView: UIView {

    var fillColor: UIColor = .systemGray {
        didSet { backgroundColor = fillColor }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = min(bounds.width, bounds.height) / 2
    }
}
