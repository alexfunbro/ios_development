import UIKit

/// Base screen for a planet or a moon. The header (circle, name, facts, summary) looks the same
/// for both, so it is filled here once and the two subclasses only add what is different.
/// A class because it uses inheritance and subclasses UIViewController.
class CelestialBodyDetailViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var badgeView: BodyBadgeView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var factsLabel: UILabel!
    @IBOutlet private weak var summaryLabel: UILabel!

    // MARK: - Header

    func showHeader(for body: any CelestialBody) {
        navigationItem.title = body.name
        badgeView.fillColor = body.color
        nameLabel.text = body.name
        factsLabel.text = body.factsText
        summaryLabel.text = body.summary
    }
}
