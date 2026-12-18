import UIKit

final class MoonDetailViewController: CelestialBodyDetailViewController {

    /// Set by the planet screen before this screen appears.
    var moon: Moon?

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let moon else { return }
        showHeader(for: moon)
    }
}
